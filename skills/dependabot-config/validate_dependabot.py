#!/usr/bin/env python3
"""
Dependabot Configuration Template Fidelity Validator
Validates generated `.github/dependabot.yml` files against their template and
rules for 100% fidelity.
"""

import os
import re
import subprocess
import sys
from pathlib import Path
from typing import List, Optional, Set
from dataclasses import dataclass
from enum import Enum

try:
    import yaml
except ImportError:  # pragma: no cover - optional dependency
    yaml = None

GUIDANCE_COMMENT_PATTERN = re.compile(
    r'^\s*#\s*(?:Only include|Only if|Only when|Include when|Include if|'
    r'Only for|Otherwise|Replace|Repeat|Do not|Note)',
    re.IGNORECASE
)
PLACEHOLDER_PATTERN = re.compile(r'\[\[[A-Z0-9_]+\]\]')
REQUIRED_TOP_LEVEL_KEYS = ("version:", "updates:")
REQUIRED_UPDATE_KEYS = ("package-ecosystem:", "directory:", "schedule:")

# Target key -> (template file, output file, rules file).
TEMPLATE_MAP = {
    "dependabot-dotnet.yml": ("dependabot-dotnet.yml", ".github/dependabot.yml", "dependabot-dotnet.md"),
    "dependabot-nuget.yml": ("dependabot-nuget.yml", ".github/dependabot.yml", "dependabot-nuget.md"),
}

# The canonical output path for every Dependabot configuration.
CANONICAL_OUTPUT = ".github/dependabot.yml"


class ValidationSeverity(Enum):
    ERROR = "ERROR"
    WARNING = "WARNING"
    INFO = "INFO"


@dataclass
class ValidationIssue:
    severity: ValidationSeverity
    message: str
    line_number: Optional[int] = None
    context: Optional[str] = None


class DependabotValidator:
    def __init__(self, repo_root: Path, force: bool = False):
        self.repo_root = repo_root
        self.skill_dir = Path(__file__).resolve().parent
        self.templates_dir = self.skill_dir / "templates"
        self.rules_dir = self.skill_dir / "rules"
        self.force = force
        self.issues: List[ValidationIssue] = []
        self._resolved_owner: Optional[str] = None
        self._resolved_owner_type: Optional[str] = None
        self._resolved_git_user: Optional[str] = None

    def validate(self, target_key: str, generated_content: str,
                 output_path: Optional[str] = None) -> List[ValidationIssue]:
        """Validate generated configuration content against its template and rules.

        Template fidelity is enforced only for personal repositories owned by
        the current git user, or whenever the caller explicitly requests the
        templates (`force`). Otherwise all fidelity checks are skipped.
        """
        self.issues = []

        if target_key not in TEMPLATE_MAP:
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Unknown target: {target_key}",
            ))
            return self.issues

        self._check_output_location(output_path or CANONICAL_OUTPUT)

        if not self._should_enforce_fidelity():
            return self.issues

        template_file, _output_file, rules_file = TEMPLATE_MAP[target_key]
        template_path = self.templates_dir / template_file
        rules_path = self.rules_dir / rules_file

        if not rules_path.exists():
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Rules not found: {rules_path}",
            ))
            return self.issues

        if not template_path.exists():
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Template not found: {template_path}",
            ))
            return self.issues

        template_content = template_path.read_text(encoding='utf-8')

        self._check_placeholders_removed(generated_content)
        self._check_guidance_comments_removed(generated_content)
        self._check_required_keys(generated_content)
        self._check_yaml_valid(generated_content)
        self._check_fixed_lines_integrity(generated_content, template_content)

        return self.issues

    def _check_output_location(self, output_path: str):
        """Refuse any output path other than the repository-root .github/ file."""
        normalised = output_path.strip().replace("\\", "/")

        if normalised.startswith("./"):
            normalised = normalised[2:]

        normalised = normalised.rstrip("/")

        if normalised.endswith(".yaml"):
            normalised = normalised[:-len(".yaml")] + ".yml"

        if normalised != CANONICAL_OUTPUT:
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Dependabot configuration must be at {CANONICAL_OUTPUT}, found: {output_path}",
                context="Dependabot reads its configuration only from .github/dependabot.yml at the repository root",
            ))

        if "/workflows/" in output_path.replace("\\", "/"):
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                "Dependabot configuration must not be placed in .github/workflows/",
                context="It is not a GitHub Actions workflow; use the github-actions-workflow skill for workflows",
            ))

    def _should_enforce_fidelity(self) -> bool:
        """Return True when the file must follow the template verbatim."""
        if self.force:
            return True

        owner = self._get_repository_owner()
        current_user = self._get_current_git_user()

        if owner is None or current_user is None:
            return False

        if owner.strip().lower() != current_user.strip().lower():
            return False

        owner_type = self._get_repository_owner_type()

        if owner_type is None:
            return False

        return owner_type.strip().lower() == "user"

    def _get_repository_owner(self) -> Optional[str]:
        """Return the repository owner from the `origin` remote, or None."""
        if self._resolved_owner is not None:
            return self._resolved_owner

        try:
            result = subprocess.run(
                ["git", "-C", str(self.repo_root), "remote", "get-url", "origin"],
                capture_output=True, text=True, timeout=10,
            )
        except (OSError, subprocess.SubprocessError):
            return None

        remote = result.stdout.strip()

        if not remote:
            return None

        owner = DependabotValidator._extract_owner(remote)
        self._resolved_owner = owner

        return owner

    def _get_current_git_user(self) -> Optional[str]:
        """Return the current git/GitHub user login, or None if unknown."""
        if self._resolved_git_user is not None:
            return self._resolved_git_user

        login = self._run_read_only_query(["gh", "api", "user", "--jq", ".login"])

        if not login:
            login = self._run_read_only_query(["git", "config", "--get", "github.user"])

        if not login:
            email = self._run_read_only_query(["git", "config", "--get", "user.email"])
            login = DependabotValidator._extract_noreply_login(email or "")

        if login:
            self._resolved_git_user = login

        return login

    def _run_read_only_query(self, command: List[str]) -> Optional[str]:
        """Run a read-only git/gh query and return its trimmed standard output."""
        try:
            result = subprocess.run(
                command if command[0] != "git" else ["git", "-C", str(self.repo_root), *command[1:]],
                capture_output=True, text=True, timeout=10,
            )
        except (OSError, subprocess.SubprocessError):
            return None

        if result.returncode != 0:
            return None

        return result.stdout.strip() or None

    @staticmethod
    def _extract_noreply_login(email: str) -> Optional[str]:
        """Extract the GitHub login from a `users.noreply.github.com` e-mail."""
        match = re.match(r"(?:\d+\+)?([^@+]+)@users\.noreply\.github\.com$", email.strip(), re.IGNORECASE)

        return match.group(1) if match else None

    def _get_repository_owner_type(self) -> Optional[str]:
        """Return the GitHub owner type for the repository, or None if unknown."""
        if self._resolved_owner_type is not None:
            return self._resolved_owner_type

        owner = self._get_repository_owner()

        if not owner:
            return None

        try:
            api_result = subprocess.run(
                ["gh", "api", f"users/{owner}", "--jq", ".type"],
                capture_output=True, text=True, timeout=10,
            )
        except (OSError, subprocess.SubprocessError):
            api_result = None

        if api_result is not None and api_result.stdout.strip():
            owner_type = api_result.stdout.strip()
            self._resolved_owner_type = owner_type
            return owner_type

        try:
            import urllib.request
            import json as _json
            with urllib.request.urlopen(
                f"https://api.github.com/users/{owner}", timeout=10
            ) as response:
                data = _json.loads(response.read().decode("utf-8"))
                owner_type = data.get("type")
            self._resolved_owner_type = owner_type
            return owner_type
        except Exception:
            return None

    @staticmethod
    def _extract_owner(remote_url: str) -> Optional[str]:
        """Extract the owner segment from a git remote URL."""
        remote_url = remote_url.strip()
        if not remote_url:
            return None

        ssh_match = re.match(r"git@[^:]+:([^/]+)/", remote_url)
        if ssh_match:
            return ssh_match.group(1)

        https_match = re.match(r"https?://[^/]+/([^/]+)/", remote_url)
        if https_match:
            return https_match.group(1)

        return None

    def _check_placeholders_removed(self, content: str):
        """Check that no [[PLACEHOLDER]] tokens remain."""
        for placeholder in PLACEHOLDER_PATTERN.findall(content):
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Unresolved placeholder: {placeholder}",
                context="Found unresolved scalar placeholder in configuration",
            ))

    def _check_guidance_comments_removed(self, content: str):
        """Check that no template guidance comments remain."""
        for index, line in enumerate(content.splitlines()):
            if GUIDANCE_COMMENT_PATTERN.match(line):
                self.issues.append(ValidationIssue(
                    ValidationSeverity.ERROR,
                    f"Template guidance comment not removed: {line.strip()[:100]}",
                    line_number=index + 1,
                    context="Directive comments must be removed from the delivered configuration",
                ))

    def _check_required_keys(self, content: str):
        """Check that the top-level structure and each update entry are present."""
        lines = [line for line in content.splitlines() if line.strip()]

        for key in REQUIRED_TOP_LEVEL_KEYS:
            if not any(line.startswith(key) for line in lines):
                self.issues.append(ValidationIssue(
                    ValidationSeverity.ERROR,
                    f"Required top-level key missing: {key.rstrip(':')}",
                    context="Dependabot configuration must define version and updates",
                ))

        for key in REQUIRED_UPDATE_KEYS:
            if not any(line.strip().lstrip("- ").startswith(key) for line in lines):
                self.issues.append(ValidationIssue(
                    ValidationSeverity.ERROR,
                    f"Required update key missing: {key.rstrip(':')}",
                    context="Every update must define package-ecosystem, directory, and schedule",
                ))

    def _check_yaml_valid(self, content: str):
        """Check that the configuration is valid YAML when a parser is available."""
        if yaml is None:
            self.issues.append(ValidationIssue(
                ValidationSeverity.INFO,
                "PyYAML unavailable; skipped YAML syntax validation",
                context="Install PyYAML to enable full syntax validation",
            ))
            return

        try:
            yaml.safe_load(content)
        except yaml.YAMLError as error:
            self.issues.append(ValidationIssue(
                ValidationSeverity.ERROR,
                f"Invalid YAML: {error}",
                context="Configuration content must parse as valid YAML",
            ))

    def _check_fixed_lines_integrity(self, content: str, template_content: str):
        """Check that fixed template lines survive into the generated configuration."""
        template_lines = template_content.splitlines()
        gated_indices = self._get_gated_indices(template_lines)
        document_lines = {
            self._normalise_line(line)
            for line in content.splitlines()
            if self._normalise_line(line)
        }

        for index, template_line in enumerate(template_lines):
            if index in gated_indices:
                continue

            prose = self._normalise_line(template_line)

            if not prose:
                continue

            if GUIDANCE_COMMENT_PATTERN.match(template_line):
                continue

            if PLACEHOLDER_PATTERN.search(template_line):
                continue

            if prose not in document_lines:
                self.issues.append(ValidationIssue(
                    ValidationSeverity.ERROR,
                    f"Fixed template line changed or missing: {prose}",
                    line_number=index + 1,
                    context="Only placeholders, conditional blocks, and guidance comments may change",
                ))

    @staticmethod
    def _normalise_line(line: str) -> str:
        """Collapse a YAML line to a single comparable form."""
        return re.sub(r'\s+', ' ', line).strip()

    @staticmethod
    def _get_gated_indices(template_lines: List[str]) -> Set[int]:
        """Return template line indices governed by a guidance-comment directive.

        A guidance comment gates the comment itself and the contiguous YAML block
        that follows it up to the next sibling (`- `) item, the next line with
        lower indentation, or the next guidance comment.
        """
        gated: Set[int] = set()

        for index, line in enumerate(template_lines):
            if not GUIDANCE_COMMENT_PATTERN.match(line):
                continue

            gated.add(index)
            cursor = index + 1

            while cursor < len(template_lines) and not template_lines[cursor].strip():
                gated.add(cursor)
                cursor += 1

            if cursor >= len(template_lines):
                continue

            first = template_lines[cursor]
            first_body = first.lstrip()
            base_indent = len(first) - len(first_body)
            is_item = first_body.startswith('- ')
            start = cursor

            while cursor < len(template_lines):
                current = template_lines[cursor]
                body = current.strip()

                if not body:
                    gated.add(cursor)
                    cursor += 1
                    continue

                indent = len(current) - len(current.lstrip())

                if indent < base_indent:
                    break

                if cursor != start and indent == base_indent:
                    if not is_item:
                        break

                    if body.startswith('- '):
                        break

                gated.add(cursor)
                cursor += 1

        return gated


def resolve_target(argument: str) -> Optional[str]:
    """Resolve a CLI target argument to a template-map key."""
    if argument in TEMPLATE_MAP:
        return argument

    if argument in ("dependabot.yml", ".github/dependabot.yml", "nuget"):
        return "dependabot-nuget.yml"

    if argument in ("dotnet", "nuget-dotnet"):
        return "dependabot-dotnet.yml"

    return None


def main():
    args = sys.argv[1:]
    force = os.environ.get("DEPENDABOT_FORCE_FIDELITY", "").strip().lower() in {"1", "true", "yes"}
    output_path = None

    while args and args[0].startswith("--"):
        if args[0] in ("--force", "--use-templates"):
            force = True
            args = args[1:]
        elif args[0] == "--output":
            if len(args) < 2:
                print("Usage: validate_dependabot.py [--force] [--output <path>] <repo_root> <target> [generated_file]")
                sys.exit(2)
            output_path = args[1]
            args = args[2:]
        else:
            break

    if len(args) < 2:
        print("Usage: validate_dependabot.py [--force] [--output <path>] <repo_root> <target> [generated_file]")
        print("  target: nuget | dependabot.yml")
        print("  If generated_file not provided, reads from stdin")
        print("  --force: enforce template fidelity regardless of repository ownership")
        sys.exit(2)

    repo_root = Path(args[0])
    target_key = resolve_target(args[1])

    if target_key is None:
        print(f"Unknown target: {args[1]}")
        print("Known targets: " + ", ".join(sorted(TEMPLATE_MAP)))
        sys.exit(2)

    if len(args) > 2:
        generated_content = Path(args[2]).read_text(encoding='utf-8')
    else:
        generated_content = sys.stdin.read()

    validator = DependabotValidator(repo_root, force=force)
    issues = validator.validate(target_key, generated_content, output_path)

    errors = [i for i in issues if i.severity == ValidationSeverity.ERROR]
    warnings = [i for i in issues if i.severity == ValidationSeverity.WARNING]

    if errors:
        print(f"VALIDATION FAILED: {len(errors)} errors, {len(warnings)} warnings")
        for issue in errors:
            print(f"  ERROR: {issue.message}")
            if issue.context:
                print(f"    Context: {issue.context}")
        sys.exit(1)

    if not validator._should_enforce_fidelity():
        print("i  Template fidelity enforcement skipped: repository is not a personal "
              "repository owned by the current git user. Pass --force (or set "
              "DEPENDABOT_FORCE_FIDELITY=1) when the template is explicitly requested.")
        sys.exit(3)

    if warnings:
        print(f"VALIDATION PASSED WITH WARNINGS: {len(warnings)} warnings")
        for issue in warnings:
            print(f"  WARNING: {issue.message}")
            if issue.context:
                print(f"    Context: {issue.context}")
        sys.exit(0)

    print("VALIDATION PASSED: 100% template fidelity confirmed")
    sys.exit(0)


if __name__ == "__main__":
    main()
