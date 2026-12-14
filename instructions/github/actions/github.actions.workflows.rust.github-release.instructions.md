---
description: "Use when creating or revising the GitHub Release workflow for a compilable Rust project. Provides the canonical template for github-release.yml."
applyTo: ".github/workflows/github-release.yml"
---

Use the canonical template `skills/github-actions-workflow/templates/github-release-rust.yml` for `.github/workflows/github-release.yml`, and its rules `skills/github-actions-workflow/rules/github-release-rust.md`.

Use this template only for compilable Rust projects, that is, projects whose `cross build --release --target <triple>` output is the release artefact. Duplicate the matrix row once per release architecture (for example `x86_64-unknown-linux-gnu` with `linux-x64`, `armv7-unknown-linux-gnueabihf` with `linux-arm`, and `aarch64-unknown-linux-gnu` with `linux-arm64`) and use the .NET-style runtime identifier in the asset name so the architectures are unambiguous. For a compilable .NET project, use `instructions/github/actions/github.actions.workflows.dotnet.github-release.instructions.md` instead. For a repository that hosts a NuGet package, use `instructions/github/actions/github.actions.workflows.nuget.github-release.instructions.md` instead. For a Kotlin Android project, use `instructions/github/actions/github.actions.workflows.kotlin.android.github-release.instructions.md` instead. For a .NET for Android project, use `instructions/github/actions/github.actions.workflows.dotnet.android.github-release.instructions.md` instead. For an Electron project, use `instructions/github/actions/github.actions.workflows.electron.github-release.instructions.md` instead. For a content-only or packaged repository, use `instructions/github/actions/github.actions.workflows.mod.github-release.instructions.md` instead.

The template must remain exactly as written, with only these exceptions:

- If the repository declares a Rust version in `rust-toolchain.toml`, include the `Determine the Rust version` step and the pinned `Setup Rust` step exactly as shown in the template, and remove the fallback `Setup Rust` step and its directive comment.
- If the repository does not declare a Rust version in `rust-toolchain.toml`, include only the fallback `Setup Rust` step (which uses the `stable` toolchain) exactly as shown in the template, and remove the `Determine the Rust version` step, the pinned `Setup Rust` step, and their directive comments.
- `[[RELEASE_ASSET_NAME]]` must be replaced with the release asset base name, without the version or archive extension (for example `tunnelkeeper`).
- `[[RELEASE_ASSET_BINARY]]` must be replaced with the compiled binary file name produced by `cross build --release --target <triple>` (for example `tunnelkeeper`).
- Each `[[BINARY_TARGET_1]]`, `[[BINARY_TARGET_2]]`, … placeholder must be replaced with one Rust target triple per release architecture (for example `x86_64-unknown-linux-gnu` for Linux 64-bit, `armv7-unknown-linux-gnueabihf` for Linux ARM32, `aarch64-unknown-linux-gnu` for Linux ARM64), duplicating the matrix row once per architecture.
- Each `arch` value (`[[RELEASE_ASSET_ARCH_1]]`, `[[RELEASE_ASSET_ARCH_2]]`, …) must be replaced with the .NET-style runtime identifier suffix for its target triple, used in the asset name: `linux-x64` for Linux 64-bit, `linux-arm` for Linux ARM32, `linux-arm64` for Linux ARM64.

Apply the complete `github-actions-workflow` skill in `skills/github-actions-workflow/SKILL.md` for the cross-file procedure, documentation synchronisation, fidelity contract, and validation.