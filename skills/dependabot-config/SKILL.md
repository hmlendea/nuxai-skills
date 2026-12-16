---
name: dependabot-config
description: "Use when creating or revising a `.github/dependabot.yml` configuration for automated dependency updates, including package-ecosystem selection, manifest directory, schedules, dependency groups, commit-message prefixes, and open pull request limits. Holds the canonical Dependabot template, its rules, the fidelity contract, and the validator."
---

# Dependabot Configuration

Use this skill for every creation or revision of `.github/dependabot.yml`, and for requests to configure automated dependency updates through GitHub Dependabot. The canonical template, its rules, the fidelity contract, and the validator all live in this skill.

Dependabot is a distinct GitHub feature, **not** a GitHub Actions workflow. Its configuration is read only from `.github/dependabot.yml` (or `.github/dependabot.yaml`) at the repository root, never from `.github/workflows/`. Do not create, name, or place the file as a workflow. For GitHub Actions workflow files, use the `github-actions-workflow` skill instead.

## Fidelity scope (precondition)

Strict template fidelity applies **only to personal repositories owned by the current git user** — repositories whose GitHub owner is a personal account (`owner.type == "User"`) and whose owner matches the current git user. Organization-owned repositories and repositories owned by another user are out of strict-fidelity scope.

The only exception is an **explicit user request** for the template. When the user explicitly asks for template-based generation, full fidelity applies regardless of who owns the repository or whether it is personal.

Confirm scope before generating or revising the configuration:

```bash
git -C <repo_root> remote get-url origin          # e.g. git@github.com:<owner>/<repo>.git
gh api repos/<owner>/<repo> --jq .owner.type      # must return "User"
gh api user --jq .login                           # current git user
# fallbacks for the current git user: git config github.user,
# then the login in a users.noreply.github.com commit e-mail
```

## Invocation Protocol

When creating or revising the configuration, the agent MUST:
1. Read this skill file first.
2. Read the corresponding template AND rules file.
3. Read the applicable repository instructions (for example the .NET, configuration, and Markdown instructions).
4. Execute the validation pipeline and the cross-file documentation procedure before output.

**Failure to read the template and rules = immediate termination.**

## Resources

| Resource | Path |
|----------|------|
| Templates | `skills/dependabot-config/templates/` |
| Rules | `skills/dependabot-config/rules/` |
| Fidelity contract | `skills/dependabot-config/fidelity.md` |
| Validator | `skills/dependabot-config/validate_dependabot.py` |

All resource paths above are relative to the skill directory `skills/dependabot-config/`.

## Target Files & Required Pairs

| Target | Output file | Template | Rules |
|--------|-------------|----------|-------|
| NuGet dependency updates (.NET application) | `.github/dependabot.yml` | `templates/dependabot-dotnet.yml` | `rules/dependabot-dotnet.md` |
| NuGet dependency updates (NuGet library) | `.github/dependabot.yml` | `templates/dependabot-nuget.yml` | `rules/dependabot-nuget.md` |

Additional ecosystems (for example `github-actions`, `npm`, `cargo`, `pip`) are added as one `updates:` entry each using the same fidelity process; derive the ecosystem string and manifest directory from repository evidence and validate with the rules before output.

## Validation Pipeline (MANDATORY — NO SHORTCUTS)

### Step 1: Template & Rules Acquisition
Read all applicable files completely — no partial reads:
- `skills/dependabot-config/templates/<template>.yml`
- `skills/dependabot-config/rules/<rules>.md`
- `skills/dependabot-config/fidelity.md`
- `skills/dependabot-config/SKILL.md`

### Step 2: Evidence Collection
Resolve every placeholder and conditional key from repository evidence: default branch, principal CI workflow name, manifest directories and package IDs, schedule policy, dependency groups, and existing commit-message convention. When no schedule policy is evidenced, default `[[SCHEDULE_INTERVAL]]` to `weekly`. Preserve unrelated working-tree changes.

### Step 3: Template Processing (strict)
Process the template top to bottom:
- Copy fixed content byte-for-byte (per `fidelity.md`).
- Replace only `[[PLACEHOLDER]]` tokens with single evidence-based values.
- Include a key gated by a `# Only include ... Otherwise, remove it:` comment only when its condition is evidenced; otherwise remove the key **and** its directive comment in their entirety.
- Strip every template guidance comment from the delivered configuration.
- Never reorder keys, rename them, or reformat indentation or quoting.

### Step 4: Cross-File Documentation Synchronisation
- Update the complete `## ⚙️ GitHub Actions` section in `README.md` with a row for the Dependabot configuration where the repository documents its automation, linking to the verified path on the default branch.
- Synchronise relevant CI, dependency, or contributor guidance in `CONTRIBUTING.md`, `SECURITY.md`, `ARCHITECTURE.md`, `ROADMAP.md`, and `docs/`.
- Where a documented dependency table exists, ensure it agrees with the current manifests.
- Update links, commands, names, filenames, and purposes; leave no stale reference.

### Step 5: Mandatory Validation (BLOCKING)
Run the validator for every affected file. ANY failure requires regeneration from Step 3.

| Check | Pass criteria |
|-------|---------------|
| File name and location | `.github/dependabot.yml` at the repository root only |
| Fixed content fidelity | Every fixed template line present verbatim (per `fidelity.md`) |
| Placeholder clearance | Zero `[[...]]` tokens remain |
| Guidance comments | Zero `# Only include ...` directives remain |
| Conditional keys | Only included with evidence; removed blocks removed entirely |
| YAML validity | The file parses as valid YAML |
| Ecosystem validity | Every `package-ecosystem` and `directory` agrees with repository evidence |
| Documentation sync | README and other documents updated and consistent |
| Security | No secrets, credentials, personal data, or unsafe scripts |
