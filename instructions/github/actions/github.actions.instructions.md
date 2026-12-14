---
description: "Use when creating or revising GitHub Actions workflow files. Defines canonical workflow file names for specific delivery targets."
applyTo: ".github/workflows/*.{yml,yaml}"
---

## Workflow File Naming Standard

When creating or revising workflow files, use these canonical file names:

- .NET Security workflows: `security.yml`
- .NET workflows: `dotnet.yml`
- Android Security workflows: `security.yml`
- Android workflows: `android.yml`
- Electron Security workflows: `security.yml`
- Bash workflows: `bash.yml`
- GitHub Release workflows: `github-release.yml`
- Nexus Mods workflows: `nexus-mods-release.yml`
- NuGet.org release workflows: `nuget-release.yml`
- PowerShell workflows: `powershell.yml`
- Python Security workflows: `security.yml`
- Release asset upload workflows: `release-assets.yml`
- Rust Security workflows: `security.yml`
- Rust workflows: `rust.yml`
- Steam Workshop workflows: `steam-workshop-release.yml`

Do not use alternative names for these workflow categories unless the user explicitly requests an exception.

## Repository Visibility Requirement

GitHub Code Scanning requires a public repository, or GitHub Enterprise Cloud with GitHub Advanced Security. Before creating or revising any `security.yml` workflow (the .NET, Android, Python, Electron, or Rust variant), confirm the repository visibility:

```bash
gh api repos/<owner>/<repo> --jq .visibility   # must return "public"
```

If the repository is `private` or `internal`, or its visibility cannot be confirmed, refuse the request and explain that CodeQL requires the repository to be public. Do not add a partial or weakened `security.yml`.

## Documentation Updates

When creating or revising GitHub Actions workflows, update all relevant documentation, repository Markdown files, README badges, and any other affected documentation to reflect the changes.

This is a cross-file procedure. Apply the complete `github-actions-workflow` skill in `skills/github-actions-workflow/SKILL.md`, which holds the canonical workflow templates under `skills/github-actions-workflow/templates/`, their rules under `skills/github-actions-workflow/rules/`, the fidelity contract, and the validator. Workflow work is incomplete until every affected document has been synchronised and validated. A workflow-only change is never sufficient.
