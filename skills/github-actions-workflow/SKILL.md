---
name: github-actions-workflow
description: "Use when creating or revising any GitHub Actions workflow, including bash, .NET, Rust, Android, Python, security, release, NuGet, Nexus Mods, Steam Workshop, release-assets, or repository-specific workflows. Holds each canonical workflow template, its rules, the fidelity contract, and the validation script; synchronises all affected documentation and validates the result."
---

# GitHub Actions Workflow

Use this skill for every creation or revision of a workflow under `.github/workflows/`, and for requests to generate any workflow covered by the repository's GitHub Actions instructions. The canonical YAML templates, their generation rules, the fidelity contract, and the validator all live in this skill. The canonical workflows currently cover Bash, PowerShell, Rust, .NET, Android, the five security variants, NuGet.org release, Nexus Mods, Steam Workshop, and the six GitHub Release variants.

Dependabot configuration is **not** a GitHub Actions workflow. For `.github/dependabot.yml`, use the `dependabot-config` skill instead; never place a Dependabot configuration under `.github/workflows/`.

## Fidelity scope (precondition)

Strict template fidelity applies **only to personal repositories owned by the current git user** — repositories whose GitHub owner is a personal account (`owner.type == "User"`) and whose owner matches the current git user. Organization-owned repositories and repositories owned by another user are out of strict-fidelity scope; the validator skips all fidelity checks for them.

The only exception is an **explicit user request** for the templates. When the user explicitly asks for template-based generation, full fidelity applies regardless of who owns the repository or whether it is personal. Pass `--force` to the validator, or set `GITHUB_ACTIONS_FORCE_FIDELITY=1`.

Confirm scope before generating or revising any workflow:

```bash
git -C <repo_root> remote get-url origin          # e.g. git@github.com:<owner>/<repo>.git
gh api repos/<owner>/<repo> --jq .owner.type      # must return "User"
gh api user --jq .login                           # current git user
# fallbacks for the current git user: git config github.user,
# then the login in a users.noreply.github.com commit e-mail
```

- Owner type `User` **and** owner equal to the current git user → enforce full template fidelity.
- Owner type `Organization`, owner is a different user, or either value cannot be confirmed → **skip** fidelity enforcement unless the templates are explicitly requested.

## Invocation Protocol

When creating or revising any workflow, the agent MUST:
1. Read this skill file first
2. Read the corresponding template AND rules file
3. Read the general Actions instruction and every applicable repository instruction
4. Execute the full validation pipeline and the cross-file documentation procedure before output

**Failure to read the template and rules = immediate termination.**

## Resources

| Resource | Path |
|----------|------|
| Templates | `skills/github-actions-workflow/templates/` |
| Rules | `skills/github-actions-workflow/rules/` |
| Fidelity contract | `skills/github-actions-workflow/fidelity.md` |
| Validator | `skills/github-actions-workflow/validate_github_actions.py` |

All resource paths above are relative to the skill directory `skills/github-actions-workflow/`.

## Target Files & Required Pairs

| Workflow | Output file | Template | Rules |
|----------|-------------|----------|-------|
| Bash | `bash.yml` | `templates/bash.yml` | `rules/bash.md` |
| .NET | `dotnet.yml` | `templates/dotnet.yml` | `rules/dotnet.md` |
| Rust | `rust.yml` | `templates/rust.yml` | `rules/rust.md` |
| Android | `android.yml` | `templates/android.yml` | `rules/android.md` |
| Android Security | `security.yml` | `templates/security-android.yml` | `rules/security-android.md` |
| .NET Security | `security.yml` | `templates/security-dotnet.yml` | `rules/security-dotnet.md` |
| Python Security | `security.yml` | `templates/security-python.yml` | `rules/security-python.md` |
| Electron Security | `security.yml` | `templates/security-electron.yml` | `rules/security-electron.md` |
| Rust Security | `security.yml` | `templates/security-rust.yml` | `rules/security-rust.md` |
| Nexus Mods | `nexus-mods-release.yml` | `templates/nexus-mods-release.yml` | `rules/nexus-mods-release.md` |
| NuGet.org release | `nuget-release.yml` | `templates/nuget-release.yml` | `rules/nuget-release.md` |
| PowerShell | `powershell.yml` | `templates/powershell.yml` | `rules/powershell.md` |
| GitHub Release (compilable .NET project) | `github-release.yml` | `templates/github-release-dotnet.yml` | `rules/github-release-dotnet.md` |
| GitHub Release (NuGet package) | `github-release.yml` | `templates/github-release-nuget.yml` | `rules/github-release-nuget.md` |
| GitHub Release (Kotlin Android project) | `github-release.yml` | `templates/github-release-kotlin-android.yml` | `rules/github-release-kotlin-android.md` |
| GitHub Release (.NET for Android project) | `github-release.yml` | `templates/github-release-dotnet-android.yml` | `rules/github-release-dotnet-android.md` |
| GitHub Release (Electron project) | `github-release.yml` | `templates/github-release-electron.yml` | `rules/github-release-electron.md` |
| GitHub Release (Rust project) | `github-release.yml` | `templates/github-release-rust.yml` | `rules/github-release-rust.md` |
| GitHub Release (content-only or packaged repository) | `github-release.yml` | `templates/github-release-mod.yml` | `rules/github-release-mod.md` |
| Steam Workshop | `steam-workshop-release.yml` | `templates/steam-workshop-release.yml` | `rules/steam-workshop-release.md` |
| Release assets | `release-assets.yml` | — (no canonical template) | `rules/release-assets.md` |

`github-release.yml` has seven mutually exclusive templates; select exactly one from evidence. Use `github-release-kotlin-android.yml` for Kotlin Android projects that build an APK through `./gradlew`, and `github-release-dotnet-android.yml` for .NET for Android projects that build a release APK through `dotnet publish` and the `android` workload. `github-release-rust.yml` covers compilable Rust projects whose `cargo build --release` output is the release artefact. `security.yml` has five mutually exclusive templates (`security-dotnet.yml`, `security-android.yml`, `security-python.yml`, `security-electron.yml`, and `security-rust.yml`); select exactly one from evidence. Use `security-python.yml` for Python repositories, `security-electron.yml` for Electron repositories, `security-rust.yml` for Rust repositories, `security-dotnet.yml` for .NET repositories — including .NET for Android repositories, whose template carries an optional `Install the Android workload` step gated by a guidance comment — and `security-android.yml` for Android projects that build an APK through Gradle. `github-release-mod.yml` covers content-only or packaged repositories — game mods, asset packs, and the like — whose distributable content is committed rather than compiled. For `release-assets.yml` and any other workflow, use the general Actions instruction and repository evidence, preserve existing behaviour, and document the workflow from its actual YAML rather than inventing a template.

## Validation Pipeline (MANDATORY — NO SHORTCUTS)

### Step 1: Template & Rules Acquisition
Read all applicable files completely — no partial reads:
- `skills/github-actions-workflow/templates/<template>.yml`
- `skills/github-actions-workflow/rules/<rules>.md`
- `skills/github-actions-workflow/fidelity.md`
- `skills/github-actions-workflow/SKILL.md`

### Step 2: Evidence Collection
Resolve every placeholder and conditional step from repository evidence: default branch, repository .NET version, MonoGame usage, primary project path and release asset glob, NuGet package ID, Nexus Mods file ID, Steam identifiers, and existing workflows. Preserve unrelated working-tree changes.

For a Windows CI failure where a formatting test rejects CRLF in tracked source, inspect the test's line-ending contract. Make formatting assertions platform-independent by accepting consistent LF or CRLF and normalising line endings before checking whitespace. Do not add a workflow checkout workaround or recommend `.gitattributes` for a test-only newline mismatch unless the user explicitly requests a repository-wide line-ending policy.

**`security.yml` visibility gate (blocking):** before creating or revising `security.yml` (any of the .NET, Android, Python, Electron, or Rust variants), confirm the repository is public with `gh api repos/<owner>/<repo> --jq .visibility`. GitHub Code Scanning requires a public repository (or GitHub Enterprise Cloud with GitHub Advanced Security). If visibility is `private` or `internal`, or cannot be confirmed, **REFUSE** the request, explain that CodeQL requires the repository to be public, and create nothing — no partial workflow and no weakened permissions.

### Step 3: Template Processing (strict)
Process the template top to bottom:
- Copy fixed workflow content byte-for-byte (per `fidelity.md`).
- Replace only `[[PLACEHOLDER]]` tokens with single evidence-based values.
- Include a step gated by a `# Only include ... Otherwise, remove it.` comment only when its condition is evidenced; otherwise remove the step **and** its directive comment in their entirety.
- Strip every template guidance comment from the delivered workflow.
- Never reformat YAML, rename or reorder jobs/steps/triggers/permissions, or change pinned action versions.

### Step 4: Cross-File Documentation Synchronisation
Enumerate every file under `.github/workflows/` and treat the complete set as the source of truth for documentation:
- Read the README template and rules before changing `README.md`: add or update the primary build badge and the security badge when their workflows exist, and update the complete `## ⚙️ GitHub Actions` section with one row for every workflow, linking each to its verified path on the default branch and describing its evidenced purpose and principal actions. Regenerate the table of contents after headings are final.
- Read the applicable policy-document template and rules before changing it: synchronise the automated-scanning section in `SECURITY.md`, and relevant CI, release, deployment, package, or contributor guidance in `CONTRIBUTING.md`, `ARCHITECTURE.md`, `ROADMAP.md`, and `docs/`.
- Update links, commands, workflow names, filenames, branches, and purposes; leave no stale references.

### Step 5: Mandatory Validation (BLOCKING)
Run the workflow fidelity validator and the Markdown fidelity validator for every affected document. ANY failure requires regeneration from Step 3.

| Check | Pass criteria |
|-------|---------------|
| File name | Matches the canonical name for the workflow category |
| Fixed content fidelity | Every fixed template line present verbatim (per `fidelity.md`) |
| Placeholder clearance | Zero `[[...]]` tokens remain |
| Guidance comments | Zero `# Only include ...` / `# Only if ...` directives remain |
| Conditional steps | Only included with evidence; removed blocks removed entirely |
| YAML validity | Workflow parses as valid YAML |
| Repository visibility | For `security.yml`, the repository is confirmed `public` |
| Documentation sync | README, SECURITY.md, and other documents updated and consistent |
| Security | No secrets, credentials, personal data, or unsafe scripts |

## Forbidden Patterns (Auto-Reject)
- ❌ Adding or revising `security.yml` in a private or internal repository
- ❌ Reformatting, renaming, or rephrasing fixed workflow content
- ❌ Reordering triggers, permissions, jobs, or steps
- ❌ Changing pinned action versions or action identifiers
- ❌ Residual `[[PLACEHOLDER]]` tokens
- ❌ Residual template guidance comments
- ❌ Half-applied conditional steps (one MonoGame step present, the other absent)
- ❌ Invalid YAML
- ❌ Stale or unsynchronised documentation
- ❌ Invented assets, identifiers, branches, or capabilities
- ❌ Exposed secrets or credentials

## Evidence Priority (Non-Negotiable)
1. Repository source, manifests, scripts, existing workflows, documentation, policy files
2. Git metadata, release tags, package metadata, configured remotes
3. Public registry, store, and hosted metadata when accessible
4. **ONE** concise user clarification if a mandatory value remains indeterminate

## Failure Behaviour
- Private or internal repository for a `security.yml` request → **REFUSE**, explain that CodeQL requires the repository to be public, and create nothing.
- Unknown mandatory value after evidence collection → **STOP** and ask ONE clarification question.
- ANY validation failure → **REGENERATE from Step 3**.
- **NEVER** output a partial workflow or unsynchronised documentation.

## Integration with Agent Workflow
This skill is invoked when a workflow under `.github/workflows/` is created or revised in a scoped personal repository, when the user explicitly requests the templates, or when validation is requested. It provides the validation pipeline and the `validate_github_actions.py` validator.

Organization-owned repositories, repositories owned by another user, and repositories whose ownership cannot be confirmed are out of strict-fidelity scope; the validator skips enforcement for them unless the templates are explicitly requested.

## Validation Script Usage

```bash
# Validate a generated workflow file
python3 skills/github-actions-workflow/validate_github_actions.py /path/to/repo dotnet.yml generated_dotnet.yml

# Validate from stdin
cat generated_dotnet.yml | python3 skills/github-actions-workflow/validate_github_actions.py /path/to/repo dotnet.yml

# Disambiguate the shared github-release.yml output
python3 skills/github-actions-workflow/validate_github_actions.py --variant nuget /path/to/repo github-release.yml generated_github_release.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant kotlin-android /path/to/repo github-release.yml generated_github_release.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant dotnet-android /path/to/repo github-release.yml generated_github_release.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant electron /path/to/repo github-release.yml generated_github_release.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant rust /path/to/repo github-release.yml generated_github_release.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant mod /path/to/repo github-release.yml generated_github_release.yml

# Disambiguate the shared security.yml output
python3 skills/github-actions-workflow/validate_github_actions.py --variant android /path/to/repo security.yml generated_security.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant python /path/to/repo security.yml generated_security.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant rust /path/to/repo security.yml generated_security.yml
python3 skills/github-actions-workflow/validate_github_actions.py --variant electron /path/to/repo security.yml generated_security.yml

# Enforce fidelity regardless of ownership (explicit template request)
python3 skills/github-actions-workflow/validate_github_actions.py --force /path/to/repo security.yml generated_security.yml
```

Exit codes:
- 0: Validation passed (100% fidelity)
- 1: Validation failed (errors found)
- 2: Script usage error
- 3: Enforcement skipped (repository is not a personal repository owned by the current git user, and templates were not explicitly requested)

## Evidence Collection Checklist

- [ ] Default branch name
- [ ] Repository visibility (`gh api repos/<owner>/<repo> --jq .visibility`) — mandatory before any `security.yml` work
- [ ] Repository .NET version (`TargetFramework`, `global.json`)
- [ ] Repository Java (JDK) version (`sourceCompatibility`, `jvmTarget`)
- [ ] Repository Python version (`python_requires`, `.python-version`, `FROM python:` tag) and dependency manifest path (`requirements.txt`, `pyproject.toml`)
- [ ] Rust version source (`rust-toolchain.toml` channel, `rust-version` in `Cargo.toml`)
- [ ] MonoGame usage
- [ ] Primary project path and release asset glob
- [ ] NuGet package ID and `NUGET_USER` secret
- [ ] Nexus Mods file ID and `NEXUSMODS_API_KEY` secret
- [ ] Steam app ID, Workshop item ID, and Steam secrets
- [ ] Existing workflows under `.github/workflows/`
- [ ] README, `SECURITY.md`, `CONTRIBUTING.md`, `ARCHITECTURE.md`, `ROADMAP.md`, and `docs/`
