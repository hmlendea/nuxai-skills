Generate or revise `.github/workflows/security.yml` using `templates/security-rust.yml`.

## Repository Visibility Precondition (Blocking)

Before creating or revising any `security.yml` workflow, determine the repository visibility:

```bash
gh api repos/<owner>/<repo> --jq .visibility   # must return "public"
```

GitHub Code Scanning requires a public repository (or GitHub Enterprise Cloud with GitHub Advanced Security). CodeQL `analyze` uploads SARIF results to the code-scanning endpoint, which returns `Resource not accessible by integration` and fails the run on a private repository under a free or Pro plan.

- Visibility `public` → proceed.
- Visibility `private` or `internal` → **REFUSE** to create or revise `security.yml`. Do not create a partial workflow, do not weaken the permissions, and do not silently drop the `analyze` step. State that CodeQL code scanning requires the repository to be public and that `security.yml` cannot be added until the repository visibility changes.
- Visibility cannot be determined → do not proceed silently; report that visibility must be confirmed before the workflow is added.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `security.yml` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

1. Use this template only for Rust repositories. For a .NET repository, use `rules/security-dotnet.md`; for an Android project that builds an APK through Gradle, use `rules/security-android.md`; for a Python repository, use `rules/security-python.md`.
2. Use an exact copy of `templates/security-rust.yml`; preserve the workflow `name`, triggers, job, permissions, steps, action versions, indentation, and whitespace layout.
3. The template must remain exactly as written, with only these exceptions:
   - The `Determine the Rust version` step and the pinned `Setup Rust` step are included only when the repository declares a Rust version in `rust-toolchain.toml`; they use the channel read from that file by the determination step.
   - The unpinned `Setup Rust` step (using the `stable` toolchain) is included only when the repository does not declare a Rust version in `rust-toolchain.toml`.
4. The two version-source variants are mutually exclusive: include exactly one of them, and never include both `Setup Rust` steps. Each variant's step or steps and their `# Only include this step if ... Otherwise, remove it.` directive comments are handled together: include a variant in its entirety, or remove it and its directive comments in their entirety.
5. Do not add, remove, rename, or reorder triggers, jobs, or steps beyond the two mutually exclusive version-source variants. Do not change the pinned action versions (`actions/checkout@v7`, `actions-rust-lang/setup-rust-toolchain@v1`, `github/codeql-action/init@v4`, `github/codeql-action/analyze@v4`).
6. Keep the `cargo-audit` vulnerability check and the CodeQL `init` and `analyze` steps exactly as written; do not substitute a different auditing tool or language.
7. The `security-events` permission must be `write`. The CodeQL `analyze` action uploads SARIF results to GitHub Code Scanning, and that upload requires the `security-events: write` scope. With `security-events: read`, the upload fails on `push` and `schedule` runs with `Resource not accessible by integration`, while `pull_request` runs still complete. GitHub's own CodeQL workflow therefore grants `security-events: write`.

### Placeholders

This template defines no placeholders.

### Failure Behaviour

- Private or internal repository → refuse, explain that CodeQL requires the repository to be public, and create nothing.
- If the repository declares a Rust version in a form other than `rust-toolchain.toml` (for example, a `rust-version` key in `Cargo.toml` or a `.rust-version` file), cease generation and request one concise clarification rather than inventing a version source; never produce a partial workflow. Never downgrade the `security-events` permission below `write`.

### Mandatory Validation Before Final Output

- The output file is named `security.yml`.
- The repository visibility was confirmed as `public` before generation.
- The workflow `name` is `Security`.
- Triggers are `push`, `pull_request` on `master`, and a weekly `schedule`.
- The `security-scan` job grants `security-events: write` and `contents: read`, and runs on `ubuntu-latest`.
- Exactly one `Setup Rust` step is present, together with its `Determine the Rust version` step when the pinned variant applies; the other variant and all directive comments are absent.
- Steps install `cargo-audit`, check for vulnerable packages with `cargo audit`, run CodeQL `init@v4` for `rust`, build the release binary, and run CodeQL `analyze@v4`.
- Every fixed template line outside the selected variant is present verbatim; no placeholder, guidance comment, or reformatted line remains.
- No secret, credential, or personal datum is exposed.

If a `security.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If no `security.yml` exists, create one from scratch.
