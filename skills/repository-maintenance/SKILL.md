---
name: repository-maintenance
description: "Use when revising repository structure, workspace automation, branch protection, dependency maintenance, Git hooks, contribution checks, or repository retirement."
---

# Repository Maintenance

## Establish The Existing Policy

1. Inspect the repository's manifests, package-manager and runtime versions, scripts, checks, release process, contribution documentation and branch rules where accessible. Distinguish observed rules from proposed policy and inaccessible remote settings.
2. Select changes for an evidenced maintenance problem. Preserve the existing default branch, licence, commit convention and merge policy unless the user requests a change. Do not prescribe a universal branch lifetime, review quota or commit convention.
3. Separate local files from remote settings and execution. Git state changes, protection changes, dependency installation, remote retirement and publication require the relevant authority; permission to compose a configuration does not authorise applying it.

## Apply Only The Relevant Controls

| Area | Procedure |
|---|---|
| Workspace and monorepo | Derive packages and boundaries from independent consumers and release requirements. Declare the workspace graph and affected checks; include generated inputs, environment and dependency revisions in build-cache identity. Do not expose credentials or private artefacts in shared caches. Verify an affected package and a dependant from reproducible inputs. |
| Scripts, linting and Git hooks | Reuse the repository's package manager and existing invocation points. Focus rapid local checks on affected content and repeat authoritative checks in CI, considering that hooks can be bypassed. Do not rewrite an existing hook or stage files as a side effect. Separate linting errors from formatter conflicts; review automated fixes prior to acceptance. |
| Branch strategy and protection | Compare the release and support process with its present branch policy. For proposed protection, identify required review, check names, protected refs and administrator or automation exceptions. Verify that required checks run for the protected branch and merge strategy; do not mandate a condition if no eligible execution can satisfy it. |
| Conflict resolution | Inspect the merge base and both sides of each conflict. Preserve independent intent and obtain clarification for incompatible changes. Resolve manifests before regenerating lockfiles with the declared package manager; verify conserved tests, unresolved markers and the affected build. Do not select one side wholesale, stage, or continue an interrupted Git operation without permission. |
| Dependency maintenance | Preserve manifest-lockfile consistency and use the package manager's reproducible installation mode where supported. Configure Dependabot or Renovate for compatibility and release groups, constraints, security priority and consequential checks; use the [Dependabot Configuration](../dependabot-config/SKILL.md) skill for `.github/dependabot.yml`. A passing test run alone does not establish that automatic merging is authorised or appropriate. Use [Supply Chain Security](../supply-chain-security/SKILL.md) for provenance, licence and vulnerability assessment. |
| Retirement | For a repository or obsolete component, enumerate consumers, maintainers, data, secrets, packages, domains, scheduled operations and support commitments. Define migration, deprecation notice, final release and credential retirement; check inbound links and integrations. Archiving does not revoke tokens or terminate external resources. Preview proposed closure or deletion individually and preserve required records. |

Verify the changed configuration and the smallest affected check using the declared tools. Report local modifications, authorised remote changes that were applied, preserved policy, and any unverified dependency or repository setting. Use [Commit Craft](../commit-craft/SKILL.md) only when preparing a commit series; this procedure does not authorise staging or committing.
