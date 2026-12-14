Generate or revise `.github/workflows/github-release.yml` using `templates/github-release-rust.yml`.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `github-release.yml` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

1. Use this template only for compilable Rust projects, that is, projects whose `cross build --release --target <triple>` output is the release artefact. Duplicate the matrix row once per release architecture (for example `x86_64-unknown-linux-gnu` with `linux-x64`, `armv7-unknown-linux-gnueabihf` with `linux-arm`, and `aarch64-unknown-linux-gnu` with `linux-arm64`) and use the .NET-style runtime identifier in the asset name so the architectures are unambiguous. For a compilable .NET project, use `rules/github-release-dotnet.md` instead. For a repository that hosts a NuGet package, use `rules/github-release-nuget.md` instead. For a Kotlin Android project that builds an APK release artefact through Gradle, use `rules/github-release-kotlin-android.md` instead. For a .NET for Android project that builds a release APK through `dotnet publish`, use `rules/github-release-dotnet-android.md` instead. For an Electron project, use `rules/github-release-electron.md` instead. For a content-only or packaged repository, use `rules/github-release-mod.md`.
2. Use an exact copy of `templates/github-release-rust.yml`; preserve the workflow `name`, triggers, permissions, job, steps, action versions, indentation, and whitespace layout.
3. The template must remain exactly as written, with only these exceptions:
   - The `Determine the Rust version` step and the pinned `Setup Rust` step are included only when the repository declares a Rust version in `rust-toolchain.toml`; they use the channel read from that file by the determination step.
   - The unpinned `Setup Rust` step (using the `stable` toolchain) is included only when the repository does not declare a Rust version in `rust-toolchain.toml`.
   - `[[RELEASE_ASSET_NAME]]`, `[[RELEASE_ASSET_BINARY]]`, and the matrix rows (`[[BINARY_TARGET_1]]` with `[[RELEASE_ASSET_ARCH_1]]`, `[[BINARY_TARGET_2]]` with `[[RELEASE_ASSET_ARCH_2]]`, duplicated once per architecture) are replaced with the evidenced asset base name, compiled binary name, target triples, and .NET-style runtime-identifier suffixes.
4. The two version-source variants are mutually exclusive: include exactly one of them, and never include both `Setup Rust` steps. Each variant's step or steps and their `# Only include this step if ... Otherwise, remove it.` directive comments are handled together: include a variant in its entirety, or remove it and its directive comments in their entirety.
5. The `contents: write` permission is required to publish the release asset and must remain.
6. The artefact archives the compiled binary directly; do not invoke an external release helper, and do not compute or publish a checksum.

### Placeholders

| Placeholder | Replacement |
|-------------|-------------|
| `[[RELEASE_ASSET_NAME]]` | The release asset base name, without the version, runtime identifier, or archive extension (for example `tunnelkeeper`). The template appends `_<version>_<arch>.tar.gz`, so the replacement is the base name only. |
| `[[RELEASE_ASSET_BINARY]]` | The compiled binary file name produced by `cross build --release --target <triple>` (for example `tunnelkeeper`). |
| `[[BINARY_TARGET_1]]`, `[[BINARY_TARGET_2]]`, … | One Rust target triple per release architecture (for example `x86_64-unknown-linux-gnu` for Linux 64-bit, `armv7-unknown-linux-gnueabihf` for Linux ARM32, `aarch64-unknown-linux-gnu` for Linux ARM64). Duplicate the matrix row once per architecture. |
| `[[RELEASE_ASSET_ARCH_1]]`, `[[RELEASE_ASSET_ARCH_2]]`, … | The .NET-style runtime identifier suffix accompanying each target triple, used in the asset name: `linux-x64` for Linux 64-bit, `linux-arm` for Linux ARM32, `linux-arm64` for Linux ARM64. |

### Failure Behaviour

- If the asset base name or the compiled artefact path cannot be determined from evidence, cease generation and ask one concise clarification question. Never invent a name or path.
- If the repository declares a Rust version in a form other than `rust-toolchain.toml` (for example, a `rust-version` key in `Cargo.toml` or a `.rust-version` file), cease generation and request one concise clarification rather than inventing a version source; never produce a partial workflow.

### Mandatory Validation Before Final Output

- The output file is named `github-release.yml`.
- The workflow `name` is `GitHub Release` and triggers on published releases.
- Top-level `permissions` sets `contents: write`.
- The `release` job runs on `ubuntu-latest`, checks out with `fetch-depth: 0`, sets up Rust at the evidenced version, extracts the version from the release tag with the leading `v` stripped, installs `cross`, builds each matrix target with `cross build --release --target <triple>`, archives each target's binary as `[[RELEASE_ASSET_NAME]]_<version>_<runtime-identifier>.tar.gz` (`linux-x64`, `linux-arm`, `linux-arm64`), and publishes every asset with `softprops/action-gh-release@v2`.
- Exactly one `Setup Rust` step is present, together with its `Determine the Rust version` step when the pinned variant applies; the other variant and all directive comments are absent.
- Every fixed template line outside the selected variant is present verbatim; no placeholder, guidance comment, or reformatted line remains.
- No secret value, credential, or personal datum is exposed.

If a `github-release.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If no `github-release.yml` exists, create one from scratch.