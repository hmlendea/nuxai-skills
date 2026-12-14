---
description: "Use when creating or revising the Rust Security GitHub Actions workflow file. Provides the canonical template for security.yml."
applyTo: ".github/workflows/security.yml"
---

Use the canonical template `skills/github-actions-workflow/templates/security-rust.yml` for `security.yml`, and its rules `skills/github-actions-workflow/rules/security-rust.md`.

Use this template only for Rust repositories. For a .NET repository, use `instructions/github/actions/github.actions.workflows.dotnet.security.instructions.md`; for an Android project that builds an APK through Gradle, use `instructions/github/actions/github.actions.workflows.android.security.instructions.md`; for a Python repository, use `instructions/github/actions/github.actions.workflows.python.security.instructions.md` instead.

## Repository Visibility Precondition (Blocking)

Before creating or revising `security.yml`, confirm the repository is public:

```bash
gh api repos/<owner>/<repo> --jq .visibility   # must return "public"
```

GitHub Code Scanning requires a public repository (or GitHub Enterprise Cloud with GitHub Advanced Security). If the repository is `private` or `internal`, or its visibility cannot be confirmed, **refuse** to create or revise `security.yml` and explain that CodeQL requires the repository to be public. Do not create a partial workflow.

The template must remain exactly as written, with only these exceptions:

- If the repository declares a Rust version in `rust-toolchain.toml`, include the `Determine the Rust version` step and the pinned `Setup Rust` step exactly as shown in the template, and remove the fallback `Setup Rust` step and its directive comment.
- If the repository does not declare a Rust version in `rust-toolchain.toml`, include only the fallback `Setup Rust` step (which uses the `stable` toolchain) exactly as shown in the template, and remove the `Determine the Rust version` step, the pinned `Setup Rust` step, and their directive comments.

The `security-events` permission must be `write`. The CodeQL `analyze` action uploads SARIF results to GitHub Code Scanning, and that upload requires the `security-events: write` scope. With `security-events: read`, the upload fails on `push` and `schedule` runs with `Resource not accessible by integration`, while `pull_request` runs still complete. GitHub's own CodeQL workflow therefore grants `security-events: write`.

Keep the `cargo-audit` dependency check and the CodeQL `init` and `analyze` steps.

Apply the complete `github-actions-workflow` skill in `skills/github-actions-workflow/SKILL.md` for the cross-file procedure, documentation synchronisation, fidelity contract, and validation.
