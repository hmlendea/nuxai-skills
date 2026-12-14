Generate or revise `.github/workflows/security.yml` using `templates/security-electron.yml`.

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

1. Use this template only for Electron repositories. For a .NET repository, use `rules/security-dotnet.md`; for an Android project that builds an APK through Gradle, use `rules/security-android.md`; for a Python repository, use `rules/security-python.md`; for a Rust repository, use `rules/security-rust.md`.
2. Use an exact copy of `templates/security-electron.yml`; preserve the workflow `name`, triggers, job, permissions, steps, action versions, indentation, and whitespace layout.
3. The template must remain exactly as written, with only this exception:
   - `[[NODE_VERSION]]` is replaced with the Node.js major version used in the repository.
4. Do not add a build step. JavaScript and TypeScript are not compiled into a distribution artefact by this workflow, so the CodeQL `init` action extracts the source without a preceding build; `npm ci` installs the evidenced dependencies.
5. The `security-events` permission must be `write`. The CodeQL `analyze` action uploads SARIF results to GitHub Code Scanning, and that upload requires the `security-events: write` scope. With `security-events: read`, the upload fails on `push` and `schedule` runs with `Resource not accessible by integration`, while `pull_request` runs still complete. GitHub's own CodeQL workflow therefore grants `security-events: write`.
6. Keep the `npm audit` vulnerability check exactly as written; do not substitute a different auditing tool. Keep the CodeQL language as `javascript-typescript`, which covers JavaScript and TypeScript sources in an Electron repository.

### Placeholders

| Placeholder | Replacement |
|-------------|-------------|
| `[[NODE_VERSION]]` | The Node.js major version used in the repository (for example `20` or `24`), consistent with `.nvmrc`, the `engines` field, documented system requirements, or the continuous-integration workflow. |

### Failure Behaviour

- Private or internal repository → refuse, explain that CodeQL requires the repository to be public, and create nothing.
- If the repository Node.js version cannot be determined from evidence, cease generation and ask one concise clarification question. Never downgrade the `security-events` permission below `write`.

### Mandatory Validation Before Final Output

- The output file is named `security.yml`.
- The repository visibility was confirmed as `public` before generation.
- The workflow `name` is `Security`.
- Triggers are `push`, `pull_request` on `master`, and a weekly `schedule`.
- The `security-scan` job grants `security-events: write` and `contents: read`, and runs on `ubuntu-latest`.
- Steps set up Node.js at the evidenced version, install dependencies with `npm ci`, check for vulnerable packages with `npm audit`, run CodeQL `init@v4` for `javascript-typescript`, and run CodeQL `analyze@v4`.
- Every fixed template line is present verbatim; no placeholder or reformatted line remains.
- No secret, credential, or personal datum is exposed.

If a `security.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If no `security.yml` exists, create one from scratch.
