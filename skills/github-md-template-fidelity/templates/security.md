This is the `SECURITY.md` template that shall be utilised.

**MANDATORY INCLUSION RULE:** Every section marked with `<!-- Only if ... -->` MUST be included in the final SECURITY.md when its condition is satisfied. Do not omit conditional sections whose conditions are met. Eliminate the entire conditional block (including heading, body, and directive comment) only when the condition is NOT met.

---

# Security Policy

[[[Brief summary of the policy objective, reporting principles, and supported-release coverage.]]]

## 📑 Table of Contents

<!-- Generate one record per ##/###/#### heading present in the final output, in order, excluding the Table of Contents heading itself. Each record must be a Markdown link to its corresponding heading anchor. Do not include emojis in the record text. -->

## 🛡️ Supported Versions

Use this table to indicate which project versions currently receive security maintenance.
<!-- `Latest version` is literal text and must not be replaced with a version number. -->

| Version | Distribution Channel | Supported |
|---------|--------------------|-----------|
| Latest version | [[Supported distribution channel 1, e.g. FlatHub]] | ✅ |
| Latest version | [[Supported distribution channel 2, e.g. GitHub Releases]] | ✅ |
| Latest version | [[Unsupported distribution channel 1, e.g. Snap Store]] | ❌ |
| Latest version | [[Unsupported distribution channel 2, e.g. AppImage]] | ❌ |
| Latest version | Unofficial third-party distribution channels | ❌ |
| Preceding versions | Any distribution channel | ❌ |

<!-- Include additional rows only when maintainers intentionally support or explicitly deprecate other versions. -->

## 🚨 Reporting a Vulnerability

Please do not disclose suspected vulnerabilities publicly before maintainers have had an opportunity to validate and remediate them.

To report a vulnerability:
- [GitHub Security Advisories](https://github.com/[[GITHUB_REPO_USERNAME]]/[[GITHUB_REPO_NAME]]/security/advisories)
- Contact the maintainers directly

## 📌 Scope

The original maintainers are not responsible for changes, modifications, or security issues introduced by downstream forks.

The subsequent report categories are in scope for this repository:
- [[In-scope category 1]]
- [[In-scope category 2]]

The subsequent categories are out of scope unless explicitly stated to the contrary:
- [[Out-of-scope category 1]]
- [[Out-of-scope category 2]]

## 📢 Disclosure Policy

This project follows coordinated disclosure:
1. Vulnerabilities are investigated privately.
2. A remediation plan is prepared and validated.
3. Public disclosure is published after a fix, mitigation, or agreed risk decision is available.
4. Credit is attributed in accordance with reporter preference and project policy.

<!-- Only if an automated dependency update configuration exists. -->
## 📦 Dependency Updates

[Dependabot](https://github.com/[[GITHUB_REPO_USERNAME]]/[[GITHUB_REPO_NAME]]/blob/master/.github/dependabot.yml) opens [[SCHEDULE_INTERVAL]] pull requests to keep NuGet package references current. <!-- Only if the `dotnet.yml` workflow exists -->Each pull request is validated by the [`.NET`](https://github.com/[[GITHUB_REPO_USERNAME]]/[[GITHUB_REPO_NAME]]/actions/workflows/dotnet.yml) workflow before merge.

<!-- Only if an automated security scanning GitHub Actions workflow exists. -->
## 🔍 Automated Security Scanning

This repository runs automated security scans [[SCAN_DESCRIPTION]]. The scan includes:
- **[[WHAT_IS_SCANNED_1]]** [[WHAT_IS_SCANNED_1_DESCRIPTION]]
- **[[WHAT_IS_SCANNED_2]]** [[WHAT_IS_SCANNED_2_DESCRIPTION]]

Results are published to the [Security](https://github.com/[[GITHUB_REPO_USERNAME]]/[[GITHUB_REPO_NAME]]/security) tab and the [Actions](https://github.com/[[GITHUB_REPO_USERNAME]]/[[GITHUB_REPO_NAME]]/actions/workflows/[[SECURITY_WORKFLOW_FILE]]) workflow page.

<!-- Only if a safe-harbour declaration is available. -->
## 🧾 Safe Harbour

If your investigation is conducted in good faith, confined to authorised scope, and disclosed responsibly, the maintainers will not pursue action for policy-compliant activity.

<!-- Only if public recognition is practised. -->
## 🙏 Recognition

We appreciate responsible disclosure. Reporters who desire public attribution may be acknowledged in release notes, advisories, or a dedicated acknowledgements section.
