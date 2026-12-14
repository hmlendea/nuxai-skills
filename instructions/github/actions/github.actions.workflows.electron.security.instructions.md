---
description: "Use when creating or revising the Electron Security GitHub Actions workflow file. Provides the canonical template for security.yml."
applyTo: ".github/workflows/security.yml"
---

Use the canonical template `skills/github-actions-workflow/templates/security-electron.yml` for `security.yml`, and its rules `skills/github-actions-workflow/rules/security-electron.md`.

Use this template only for Electron repositories. For a .NET repository, use `instructions/github/actions/github.actions.workflows.dotnet.security.instructions.md`; for an Android project that builds an APK through Gradle, use `instructions/github/actions/github.actions.workflows.android.security.instructions.md`; for a Python repository, use `instructions/github/actions/github.actions.workflows.python.security.instructions.md`; for a Rust repository, use `instructions/github/actions/github.actions.workflows.rust.security.instructions.md` instead.

## Repository Visibility Precondition (Blocking)

Before creating or revising `security.yml`, confirm the repository is public:

```bash
gh api repos/<owner>/<repo> --jq .visibility   # must return "public"
```

GitHub Code Scanning requires a public repository (or GitHub Enterprise Cloud with GitHub Advanced Security). If the repository is `private` or `internal`, or its visibility cannot be confirmed, **refuse** to create or revise `security.yml` and explain that CodeQL requires the repository to be public. Do not create a partial workflow.

The template must remain exactly as written, with only this exception:

- `[[NODE_VERSION]]` must be replaced with the Node.js major version used in the repository.

The `security-events` permission must be `write`. The CodeQL `analyze` action uploads SARIF results to GitHub Code Scanning, and that upload requires the `security-events: write` scope. With `security-events: read`, the upload fails on `push` and `schedule` runs with `Resource not accessible by integration`, while `pull_request` runs still complete. GitHub's own CodeQL workflow therefore grants `security-events: write`.

JavaScript and TypeScript do not require a build step for this template. Keep the `npm audit` dependency check and the CodeQL `init` and `analyze` steps, with the CodeQL language set to `javascript-typescript`.

Apply the complete `github-actions-workflow` skill in `skills/github-actions-workflow/SKILL.md` for the cross-file procedure, documentation synchronisation, fidelity contract, and validation.
