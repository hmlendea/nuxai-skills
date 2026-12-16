Generate or revise `.github/dependabot.yml` for a .NET application repository using `templates/dependabot-dotnet.yml`.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `dependabot.yml` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

1. Use this template only for .NET repositories that build applications or services and do **not** publish a consumable NuGet package: the repository controls its own dependency resolution and ships built artefacts. For NuGet libraries — repositories that host a package published to a registry — use `rules/dependabot-nuget.md` and `templates/dependabot-nuget.yml` instead.
2. Start from an exact copy of `templates/dependabot-dotnet.yml`; preserve keys, ordering, indentation, and quoting.
3. Replace only `[[PLACEHOLDER]]` tokens with single evidence-based values.
4. `versioning-strategy: "increase"` is fixed content for this template and must remain: an application always increases its references to the latest resolvable version, since no downstream consumer constrains its ranges.
5. The `include: "scope"` key is gated by an adjacent `# Only include this key when ... Otherwise, remove it:` comment. Include the key **and** its directive comment only when the repository's commit convention requires a Conventional-Commits scope; otherwise remove the key **and** its directive comment in their entirety.
6. Repeat the `[[GROUP_NAME]]` block once per evidenced dependency group and then remove the placeholder block; when no group is evidenced, remove the entire `groups:` key.
7. Remove every guidance comment from the delivered file; the delivered `dependabot.yml` contains no `# Only include ...` comment.

### Placeholders

| Placeholder | Replacement |
|-------------|-------------|
| `[[CI_WORKFLOW_NAME]]` | Display name of the repository's principal validation workflow, in backticks in the comment (for example the `.NET` workflow's name, `.NET`). |
| `[[MANIFEST_DIRECTORY]]` | Repository-root-relative directory holding the manifests to watch; `/` when manifests are at the repository root. Add one `updates:` entry per distinct manifest directory. |
| `[[SCHEDULE_INTERVAL]]` | `daily`, `weekly`, or `monthly`. Use the value from repository maintenance policy; when the policy does not specify one, use `weekly`. |
| `[[OPEN_PULL_REQUESTS_LIMIT]]` | Integer limit on concurrently open Dependabot pull requests. |
| `[[GROUP_NAME]]` | Kebab-case name for a dependency group (for example `test-dependencies`). |
| `[[GROUPED_PACKAGE]]` | NuGet package ID included in the group; repeat the line per package. |
| `[[COMMIT_PREFIX]]` | Commit subject prefix for runtime dependency updates, matching the repository convention (for example `deps`). |
| `[[COMMIT_PREFIX_DEVELOPMENT]]` | Commit subject prefix for development-only dependency updates; usually equal to `[[COMMIT_PREFIX]]`. |

### Failure Behaviour

- If a mandatory value (manifest directory, principal CI workflow name, or commit prefix) cannot be determined from evidence, cease generation and ask one concise clarification question. Never invent a group membership or prefix; the documented `weekly` fallback for `[[SCHEDULE_INTERVAL]]` is not an invention.
- If the repository publishes a consumable NuGet package, cease generation with this template and use `rules/dependabot-nuget.md` instead.

### Mandatory Validation Before Final Output

- The output file is named `.github/dependabot.yml` and is valid YAML that parses.
- `version: 2` is present, followed by an `updates:` list.
- Every `package-ecosystem` value is a supported ecosystem string and every `directory` exists and contains the manifests it watches.
- `versioning-strategy: "increase"` is present with its descriptive comment intact.
- `include: "scope"` is present only when evidenced, and its directive comment is removed.
- Every group name and package ID agrees with repository evidence; no empty `groups:` key or unused placeholder remains.
- The `# Only include ...` guidance comment and any unused guidance comments are removed.
- No secret, credential, personal datum, or private registry token is exposed.

If a `.github/dependabot.yml` previously exists, preserve any content that is correct and up to date, and revise only what has changed or is missing. If none exists, create one from scratch.
