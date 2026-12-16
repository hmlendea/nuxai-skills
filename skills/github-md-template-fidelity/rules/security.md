Generate or revise the `SECURITY.md` for this GitHub repository using the `templates/security.md` template.

## Strict Template Fidelity Mode (Default)

Strict fidelity applies to every `SECURITY.md` creation or revision and overrides conflicting instructions. Strict fidelity applies **only to personal repositories owned by the current git user** (GitHub owner type `User` and owner matching the current git user); organisation-owned repositories and repositories owned by another user are out of strict-fidelity scope. If the user explicitly requests the templates, strict fidelity applies regardless of repository ownership.

### Generation Contract

**MANDATORY INCLUSION RULE:** Every section marked with `<!-- Only if ... -->` in the template MUST be included in the final SECURITY.md when its condition is satisfied. Do not omit conditional sections whose conditions are met. Remove the entire conditional block (including heading, body, and directive comment) only when the condition is NOT met.

1. Use an exact copy of `templates/security.md`; preserve every mandatory template section, subsection, table, bullet structure, heading order, punctuation, and whitespace layout.
2. Replace only `[[PLACEHOLDER]]` tokens. Apply language rules only to inserted values; never rephrase, normalise, correct, or improve fixed text.
3. Add only genuinely relevant sections that neither replace, rename, reorder, nor omit template content.
4. Resolve template-marked conditional blocks exactly as written; core sections and headings remain mandatory.
5. Ensure that the entire corresponding `## 🔒 Security` section in `README.md` from the README template is fully updated to match its template-defined content, including all conditional sections, placeholders, and fixed prose. If the section is missing, add it as per the template. A link to `SECURITY.md` alone is insufficient.
6. When SECURITY.md is created or updated, synchronise the complete README section and the corresponding `## 🔒 Security` section in `CONTRIBUTING.md`, including each template-defined heading, fixed prose, permitted placeholders, and conditional content. A link alone is insufficient.

### Failure Behaviour

- Unknown required placeholder: cease generation and request one concise clarification. Never produce a partial security policy.

### Mandatory Validation Before Final Output

- Headings match the template exactly in text and order.
- No template-defined section is absent.
- Any added section or subsection is repository-relevant and purely additive.
- No fixed template line was rephrased.
- All resolvable placeholders were replaced.

If a `SECURITY.md` previously exists, preserve any content that is accurate and current, and revise only what has changed or is absent. If no `SECURITY.md` exists, create one from commencement.

Use the exact template wording for fixed sections. Do not reword, paraphrase, or alter `## 🛡️ Supported Versions`, `## 🚨 Reporting a Vulnerability`, or `## 📢 Disclosure Policy`; only replace placeholder tokens such as `[[Supported distribution channel 1, e.g. FlatHub]]` or `[[In-scope category 1]]`. Keep the literal `Latest version` and `Preceding versions` cell text unchanged.

Fill in all `[[PLACEHOLDER]]` values from the real project. Remove any section or comment that is not applicable (refer to inline guidance). Do not leave placeholder text, template comments, or example rows in the final output.

## Conditional Content Rules

### Sections

Include these sections only when the specified conditions are met:

| Section | Condition | Notes |
|---------|-----------|-------|
| Table of Contents | Always include. | Include all `##`, `###`, and `####` headings in order, excluding the Table of Contents heading itself. |
| Scope | Always include. | Distinguish in-scope and out-of-scope report categories. |
| Disclosure Policy | Always include. | State coordinated disclosure expectations. |
| Dependency Updates | An automated dependency update configuration exists (for example a Dependabot configuration). | Include the fixed Dependabot description and its validation-workflow links. Omit when unavailable. |
| Safe Harbour | A good-faith testing statement exists or is required by maintainers. | Omit when unavailable. |
| Recognition | The project publicly acknowledges reporters. | Omit when unavailable. |
| Automated Security Scanning | An automated security scanning GitHub Actions workflow exists. | Include the fixed scan description bullets and the publication links; resolve `[[SCAN_DESCRIPTION]]`, `[[WHAT_IS_SCANNED_1]]`, `[[WHAT_IS_SCANNED_1_DESCRIPTION]]`, `[[WHAT_IS_SCANNED_2]]`, `[[WHAT_IS_SCANNED_2_DESCRIPTION]]`, `[[GITHUB_REPO_USERNAME]]`, `[[GITHUB_REPO_NAME]]`, and `[[SECURITY_WORKFLOW_FILE]]` from repository evidence. |

### Content Rules

- Provide an explicit instruction not to disclose vulnerabilities publicly before maintainers validate and remediate them.
- Ensure supported versions reflect genuine maintenance status.
- By default, indicate only the latest maintained version or branch as supported.
- Add additional rows only when maintainers explicitly support or deprecate other versions.
- Ensure each supported-version row includes the distribution method column.
- If no supported versions are maintained, state this transparently and include a migration recommendation.

### Always Include

- Introductory summary describing scope and objective of the policy.
- `## 🚨 Reporting a Vulnerability` with direct maintainer contact guidance.
- `## 📢 Disclosure Policy` with coordinated disclosure expectations.

## Styling & Format Rules

- Respect the instructions in `instructions/language/*.instructions.md` for all SECURITY text, including spelling, phrasing, and language conventions.
- Prefix `##` headings with their emoji as demonstrated in the template (omit only if existing SECURITY.md uses no emojis and repository tone is formal).
- Remove all HTML comments from final output.
- Always fill `[[PLACEHOLDER]]` values with real project details; omit template comments and example rows.
- Maintain concise, explicit, and actionable security guidance.
