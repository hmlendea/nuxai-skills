---
description: "Use when creating or revising the Rust GitHub Actions workflow file. Provides the canonical template for rust.yml."
applyTo: ".github/workflows/rust.yml"
---

Use the canonical template `skills/github-actions-workflow/templates/rust.yml` for `rust.yml`, and its rules `skills/github-actions-workflow/rules/rust.md`.

The template must remain exactly as written, with only these exceptions:

- If the repository declares a Rust version in `rust-toolchain.toml`, include the `Determine the Rust version` step and the pinned `Setup Rust` step exactly as shown in the template, and remove the fallback `Setup Rust` step and its directive comment.
- If the repository does not declare a Rust version in `rust-toolchain.toml`, include only the fallback `Setup Rust` step (which uses the `stable` toolchain) exactly as shown in the template, and remove the `Determine the Rust version` step, the pinned `Setup Rust` step, and their directive comments.

Apply the complete `github-actions-workflow` skill in `skills/github-actions-workflow/SKILL.md` for the cross-file procedure, documentation synchronisation, fidelity contract, and validation.
