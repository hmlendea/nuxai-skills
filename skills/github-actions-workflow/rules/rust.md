Generate or revise `.github/workflows/rust.yml` using `templates/rust.yml`.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `rust.yml` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

1. Use an exact copy of `templates/rust.yml`; preserve the workflow `name`, triggers, permissions, job, steps, action versions, indentation, and whitespace layout.
2. The template must remain exactly as written, with only these exceptions:
   - The `Determine the Rust version` step and the pinned `Setup Rust` step are included only when the repository declares a Rust version in `rust-toolchain.toml`; they use the channel read from that file by the determination step.
   - The unpinned `Setup Rust` step (using the `stable` toolchain) is included only when the repository does not declare a Rust version in `rust-toolchain.toml`.
3. The two version-source variants are mutually exclusive: include exactly one of them, and never include both `Setup Rust` steps. Each variant's step or steps and their `# Only include this step if ... Otherwise, remove it.` directive comments are handled together: include a variant in its entirety, or remove it and its directive comments in their entirety.
4. When the pinned variant is included, place its steps immediately after checkout and before the fallback `Setup Rust` step's position (that is, where the fallback step would have stood).
5. Remove all guidance comments from the final output; the delivered `rust.yml` contains no `# Only include ...` comments.
6. Do not add, remove, rename, or reorder triggers, jobs, or steps beyond the two mutually exclusive version-source variants. Do not change the pinned action versions (`actions/checkout@v7`, `actions-rust-lang/setup-rust-toolchain@v1`).

### Placeholders

This template defines no placeholders.

### Failure Behaviour

- If the workflow must validate a non-default branch, cease generation and request one concise clarification before diverging from `master`. Never produce a partial workflow.
- If the repository declares a Rust version in a form other than `rust-toolchain.toml` (for example, a `rust-version` key in `Cargo.toml` or a `.rust-version` file), cease generation and request one concise clarification rather than inventing a version source; never produce a partial workflow.

### Mandatory Validation Before Final Output

- The output file is named `rust.yml`.
- The workflow `name` is `Rust`.
- Triggers are `push` and `pull_request` on `master`.
- Top-level `permissions` sets `contents: read`.
- The `build` job runs on `ubuntu-latest` and performs format check, clippy lint, release build, and test.
- Exactly one `Setup Rust` step is present, together with its `Determine the Rust version` step when the pinned variant applies; the other variant and all directive comments are absent.
- `actions/checkout@v7` and `actions-rust-lang/setup-rust-toolchain@v1` are the pinned action versions.
- Every fixed template line outside the selected variant is present verbatim; no placeholder, guidance comment, or reformatted line remains.
- No secret, credential, or personal datum is exposed.

If a `rust.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If no `rust.yml` exists, create one from scratch.
