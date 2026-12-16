# Dependabot Configuration Template Fidelity

This rule applies **only to personal repositories owned by the current git user** — repositories whose GitHub owner is a personal account (`owner.type == "User"`) and whose owner matches the current git user. Organization-owned repositories and repositories owned by another user are out of strict-fidelity scope. When the user explicitly requests the template, this rule applies regardless of who owns the repository or whether it is personal.

## Location Is Not Negotiable

The configuration is read only from `.github/dependabot.yml` (or `.github/dependabot.yaml`) at the repository root. It is **not** a GitHub Actions workflow and must never be placed in, or named within, `.github/workflows/`. A `dependabot.yml` under `.github/workflows/` is parsed as an Actions workflow and does not configure Dependabot. Workflow files belong to the `github-actions-workflow` skill.

## Fixed Content Is Immutable

Every template line outside of `[[PLACEHOLDER]]` tokens and template guidance comments must be copied byte-for-byte into the output file:

- `version` and the top-level `updates` list
- `package-ecosystem`, `directory`, and `schedule` keys and their values
- `open-pull-requests-limit`
- `groups` keys, group names, and `patterns` entries
- `commit-message` keys and prefixes
- Key ordering, indentation, quoting style, and blank lines
- Comments that are not guidance directives

## What May Change

1. **Scalar placeholders** — `[[UPPER_SNAKE_CASE]]` tokens replaced with single evidence-based values
2. **Conditional keys** — a key gated by an adjacent `# Only include ... Otherwise, remove it:` comment, included or removed in its entirety
3. **Repeatable blocks** — a block carrying a `Repeat` directive, duplicated once per evidenced record and then removed
4. **Guidance comments** — every `# Only include ...`, `# Only if ...`, `# Otherwise, remove it:`, `# Repeat ...`, and equivalent directive comment stripped from the delivered file

## What Must Never Change

- ❌ Reordering, renaming, or reformatting keys
- ❌ Changing `package-ecosystem` values, schedules, or limits beyond evidenced placeholders
- ❌ Inventing group names, package IDs, prefixes, or directories
- ❌ Keeping a template guidance comment in the delivered file
- ❌ Placing the file anywhere other than the repository root `.github/` directory

## Cross-Document Synchronisation

When creating or revising the configuration, the corresponding documentation is part of the same change. The `## ⚙️ GitHub Actions` section in `README.md`, and any dependency, CI, or contributor guidance in `CONTRIBUTING.md`, `SECURITY.md`, `ARCHITECTURE.md`, `ROADMAP.md`, or `docs/`, must reflect the configuration's evidenced purpose and path. Documented dependency tables must agree with the current manifests.

## Enforcement

This rule is validated by `validate_dependabot.py`. Any output that reorders fixed content, keeps a guidance comment, leaves an unresolved placeholder, or places the file outside `.github/` will be rejected and must be regenerated from the template source.