---
description: "Use for every `.github/dependabot.yml` configuration. Obligates the agent to apply the `dependabot-config` skill, which provides the canonical template, rules file, output path, fidelity contract, and validator."
applyTo: "**/dependabot.{yml,yaml}"
---

## Mandatory Skill

Every Dependabot configuration file is governed by the `dependabot-config` skill. Invoking that skill is mandatory, not optional: read `skills/dependabot-config/SKILL.md` before creating or revising any such file, and apply it in full — its scope precondition, template processing, documentation synchronisation, fidelity contract, and validation pipeline. Do not create or revise a Dependabot configuration from memory or from any partial reading of the skill.

Use the canonical template `skills/dependabot-config/templates/dependabot-nuget.yml` and its rules `skills/dependabot-config/rules/dependabot-nuget.md` for NuGet dependency updates in a repository that publishes a consumable NuGet package. For a .NET application or service repository that does not publish a package, use `skills/dependabot-config/templates/dependabot-dotnet.yml` and its rules `skills/dependabot-config/rules/dependabot-dotnet.md` instead.

## Location

Dependabot configuration belongs at `.github/dependabot.yml` (or `.github/dependabot.yaml`) in the repository root. It is **not** a GitHub Actions workflow. Never place it in, or name it within, `.github/workflows/`; GitHub Actions workflow files are governed by the `github-actions-workflow` skill.

## Content

- Preserve `version: 2` and the `updates` list.
- Replace only the template placeholders with evidence from the repository's manifests, existing workflows, and commit convention.
- Remove every guidance comment from the delivered file.
- Include `include: "scope"` only when the repository's commit convention requires a Conventional-Commits scope; otherwise remove it, so subjects render as `deps: Bump <package> from <old> to <new>` rather than `deps(deps): Bump ...`.

Run `skills/dependabot-config/validate_dependabot.py` before finishing, and synchronise the repository documentation that describes the automation.