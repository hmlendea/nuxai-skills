Generate or revise `.github/workflows/github-release.yml` using `templates/github-release-dotnet.yml`.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `github-release.yml` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

1. Use this template only for compilable .NET projects, that is, projects that build to release assets. Do not use it for NuGet packages. For a repository that hosts a NuGet package, use `rules/github-release-nuget.md` instead. For a Kotlin Android project that builds an APK release artefact through Gradle, use `rules/github-release-kotlin-android.md` instead. For a .NET for Android project that builds a release APK through `dotnet publish`, use `rules/github-release-dotnet-android.md` instead.
2. Use an exact copy of `templates/github-release-dotnet.yml`; preserve the workflow `name`, triggers, permissions, job, steps, action versions, indentation, and whitespace layout.
3. The template must remain exactly as written, with only the placeholders replaced.
4. The `contents: write` permission is required to publish release assets and must remain.

### Placeholders

The workflow-level `env` block holds the project-specific values; steps reference them as shell variables.

| Placeholder | Replacement |
|-------------|-------------|
| `[[APPLICATION_NAME]]` | The application (repository) name used as the release artefact prefix, for example `personal-presentation-website`. Derive it from the repository name. |
| `[[BINARY_FILE_LABEL]]` | The binary file name label replaced by `[[APPLICATION_NAME]]` when a lone binary is renamed, for example `PersonalPresentationWebsite`. Derive it from the primary project's file name without `.csproj` (or its `<RootNamespace>` when set). |
| `[[MAIN_PROJECT_DIRECTORY]]` | The repository-relative directory of the primary project, for example `PersonalPresentationWebsite`. Derive it from the primary project file path. |
| `[[MAIN_PROJECT_FILE]]` | The repository-relative path of the primary project file, for example `PersonalPresentationWebsite/PersonalPresentationWebsite.csproj`. Its `TargetFramework` determines the .NET version. |

### Behaviour

- The `release` job runs a matrix over the supported runtime identifiers (`linux-arm`, `linux-arm64`, `linux-x64`, `osx-arm64`, `osx-x64`, `win-arm64`, `win-x64`) with `fail-fast: false`; each matrix job publishes its own self-contained artefact for its runtime (`dotnet publish --self-contained true`). Do not substitute a remote release script.
- The release tag version is validated as semantic versioning, and the version, assembly version (`<major>.<minor>.<patch>.0`), file version, and informational version are set from it.
- Gitignored data files (`Data/*.json`, `Data/*.xml` under the main project directory) are removed from the publish output.
- A lone output file is copied, renamed to `<APPLICATION_NAME>_<version>_<rid>`; otherwise the output directory is packaged as `<APPLICATION_NAME>_<version>_<rid>.zip` with `zip -q -9`.
- Each matrix job attaches its artefact to the release with `softprops/action-gh-release@v2`; do not publish through a glob.

### Failure Behaviour

- If any `env` placeholder value cannot be determined from evidence, cease generation and ask one concise clarification question. Never invent a value.

### Mandatory Validation Before Final Output

- The output file is named `github-release.yml`.
- The workflow `name` is `GitHub Release` and triggers on published releases.
- Top-level `permissions` sets `contents: write`.
- The `env` block sets `APPLICATION_NAME`, `BINARY_FILE_LABEL`, `MAIN_PROJECT_DIRECTORY`, and `MAIN_PROJECT_FILE` from evidence; no step hardcodes the project path.
- The `release` job determines the .NET version from `${MAIN_PROJECT_FILE}`, validates the tag as semantic versioning, publishes one self-contained artefact per matrix runtime identifier, and attaches it with `softprops/action-gh-release@v2`.
- Every fixed template line is present verbatim; no placeholder or reformatted line remains.
- No secret value, credential, or personal datum is exposed.

If a `github-release.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If no `github-release.yml` exists, create one from scratch.
