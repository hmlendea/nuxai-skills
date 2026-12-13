[![Donate](https://img.shields.io/badge/-%E2%99%A5%20Donate-%23ff69b4)](https://hmlendea.go.ro/funding)
[![Build Status](https://github.com/hmlendea/github-copilot-memories/actions/workflows/verification.yml/badge.svg)](https://github.com/hmlendea/github-copilot-memories/actions/workflows/verification.yml)
[![License](https://img.shields.io/github/license/hmlendea/github-copilot-memories)](https://github.com/hmlendea/github-copilot-memories/blob/master/LICENSE)

# GitHub Copilot Memories

A curated collection of instruction files and skills that encode reusable coding standards, documentation templates, language conventions, and domain-specific guidance for GitHub Copilot Chat and OpenAI Codex.

## 📑 Table of Contents

- [Capabilities](#capabilities)
- [Use Cases](#use-cases)
- [Usage](#usage)
- [Installation](#installation)
  - [Installation from Source](#installation-from-source)
    - [GitHub Copilot](#github-copilot)
    - [OpenAI Codex](#openai-codex)
    - [All Supported Hosts](#all-supported-hosts)
- [Configuration](#configuration)
- [Integrations](#integrations)
- [Privacy and Data](#privacy-and-data)
- [Development](#development)
  - [Requirements](#requirements)
  - [Setup](#setup)
  - [Test](#test)
  - [Continuous Integration](#continuous-integration)
- [GitHub Actions](#github-actions)
- [Project Structure](#project-structure)
  - [Directories](#directories)
- [Architecture](#architecture)
- [Roadmap](#roadmap)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [Code of Conduct](#code-of-conduct)
- [Acknowledgements](#acknowledgements)
- [Security](#security)
- [Support](#support)
- [Project Engagement](#project-engagement)
- [License](#license)

## ✨ Capabilities

- Applies shared coding, naming, error-handling, security, and documentation principles across supported file types.
- Provides specialised guidance for C#, HTML, Java, JavaScript, Kotlin, Python, Rust, TypeScript, shell scripts, XML, MethodScript, PolyGlot dictionaries, Markdown, MonoGame, and NuciXNA.
- Generates evidence-based README, architecture, roadmap, privacy, security, and GitHub Actions documents from strict templates.
- Assesses secrets handling, credential exposure, rotation, and vault integration against OWASP and NIST guidance.
- Prevents secrets, credentials, personal data, system-specific details, and private agent configuration details from leaking into tracked files, commits, publications, or third-party requests through an always-on security instruction and the mandatory `leak-prevention` scan.
- Reviews code, pull requests, and diffs against OWASP ASVS 4.0.3 and the CWE Top 25 (2024), reporting severity-rated findings and remediation.
- Reviews REST, GraphQL, gRPC, and hybrid APIs against the OWASP API Security Top 10:2023, with C# and .NET guidance.
- Assesses prompt injection risk in LLM-integrated applications against OWASP LLM01:2025 and MITRE ATLAS AML.T0051.
- Reviews AI agent architectures against OWASP Agentic AI threats and NIST AI RMF 1.0, covering permissions, trust boundaries, and rollback.
- Reviews and repairs user interfaces against a prioritised rule set covering accessibility, interaction, performance, layout, typography, animation, forms, and navigation, with a browser-driven audit.
- Audits website discoverability with [SEO Audit](skills/seo-audit/SKILL.md), covering technical indexing, content, structured data, sitemaps, links, AI search and publication at scale. [GitHub Discoverability](skills/github-discoverability/SKILL.md) assesses repository metadata, documentation and measurement; existing [performance](skills/performance-profiler/SKILL.md) and [localisation](skills/i18n-localization/SKILL.md) procedures cover Core Web Vitals, image delivery and hreflang.
- Maintains British English and Romanian language preferences through the mandatory `english-language` and `romanian-language` skills, applied to every file.
- Defines test design, edge-case coverage, test suite auditing, shared test values, and manual QA acceptance criteria.
- Provides [Playwright Testing](skills/playwright-testing/SKILL.md) for browser, component and API regression checks, with browser exploration, Cypress and Selenium migration, and CI selection procedures. [Test Design](skills/test-design/SKILL.md), [Browser Diagnostics](skills/failure-triage/references/playwright.md) and [Browser Test Handoff](skills/qa-acceptance/references/browser-test-handoff.md) cover case selection, trace analysis and manual case conversion.
- Observes a pull request to merge readiness through the `pr-babysit` skill, verifying each finding before correction.
- Verifies a release after publication or deployment through the `release-verification` skill, per surface and with explicit coverage gaps.
- Verifies its own content in continuous integration by executing the instruction-gate hook tests, validating every governed GitHub document against its template, and parsing every workflow file.
- Uses narrowly scoped `applyTo` globs and semantic descriptions so Copilot receives relevant guidance for each file, except for the always-on safeguards and the language instructions, which deliberately apply to every file.
- Resolves paths and addresses from the agent home `Locations.md` registry before searching or inferring them.
- Shares progress, decisions, context, data, and utilities across sessions through a Git-excluded local work directory that no tracked artefact mentions, governed by the `work-directory` skill.
- Provides a Codex `AGENTS.md` entry point for selecting relevant files from the shared instruction library.
- Provides the opt-in **Token Saver** (restricted tools, terse reporting) and **LiteLLM** (pre-execution instruction gating, semantic audits) agents.
- Provides game-modding conventions for MethodScript, Imperator: Rome, Stellaris, Crusader Kings II and III, Civilization IV, V, VI, and Beyond Earth, Victoria 3, Europa Universalis V, Old World, and Total War: Rome Remastered.
- Provides on-demand procedures for context, implementation planning, research, review, migration, profiling, localisation, memory, documentation, release, reverse engineering, and workflow automation.
- Provides [Reverse Engineering](skills/reverse-engineering/SKILL.md) for evidence-led investigation of shipped artefacts, runtime behaviour, binaries, packages, captures, and firmware.
- Turns agreed requirements into [specifications and dependent tickets](skills/implementation-planning/references/requirements-and-tickets.md). Separate on-demand skills cover [issue triage](skills/issue-triage/SKILL.md), [software module design](skills/module-design/SKILL.md) and [technical explanations](skills/technical-explanation/SKILL.md). Skill-authoring rules reside in [the skill authoring instructions](instructions/common/common.skills.instructions.md), while context-cost guidance resides in [instruction-budget audit](skills/instruction-budget-audit/SKILL.md).
- Maps business terms and invariants with [domain modelling](skills/domain-modelling/SKILL.md), specifies storage and replay guarantees with [data system design](skills/data-system-design/SKILL.md), and assesses dependency failures with [service resilience](skills/service-resilience/SKILL.md). Use [refactoring](skills/refactoring/SKILL.md) to restructure code while preserving observable results.
- Extends engineering guidance with [MCP tool design](skills/module-design/references/mcp-tool-design.md), [technical debt assessment](skills/refactoring/SKILL.md), [incident review](skills/failure-triage/references/service-incident-review.md) and [launch readiness and release notes](skills/release-verification/references/launch-readiness.md).
- Provides focused procedures for [API design](skills/api-design/SKILL.md), [deployment design](skills/deployment-design/SKILL.md), [web applications](skills/web-application-design/SKILL.md), [mobile applications](skills/mobile-application-design/SKILL.md), [model systems](skills/model-system-design/SKILL.md) and [repository maintenance](skills/repository-maintenance/SKILL.md). Existing design, data, resilience, release and test procedures incorporate related concepts without duplicating their responsibilities.
- Holds each document and workflow template, its rules, the fidelity contract, and the validation script in the corresponding skill, so they load only for generation tasks.
- Triggers documentation updates for affected repository files whenever a skill modifies code or dependencies.

## 🎯 Use Cases

- **GitHub Copilot Chat users:** Apply reusable coding standards, documentation templates, and domain-specific guidance to their projects.
- **OpenAI Codex users:** Read the shared instruction library through a global `AGENTS.md` entry point and invoke skills on demand.
- **Repository maintainers:** Generate and validate template-governed GitHub documents and Actions workflows against a fixed fidelity contract.
- **Application and game-mod developers:** Apply framework, language, and game-specific conventions from the on-demand skills.

## 🚀 Usage

After installation, access a project in VS Code and submit a normal Copilot Chat request. Matching instruction files are selected through their `applyTo` globs and descriptions.

For example, to revise a repository README, submit:

```text
Update the README
```

The README rules inspect repository evidence, select applicable template sections, and revise the existing `README.md` in place.

For cost-sensitive coding work, select **Token Saver** from the agent picker. It limits operations to reading, searching, editing, and terminal execution; it neither delegates to subagents nor permits implicit model invocation.

For instruction-compliance audits, select **LiteLLM**. The [agent definition](agents/litellm.agent.md) keeps default tools and the selected model, reads applicable instructions and skills in full, and adds pre-action, post-action, and final semantic audits. The local agent hook injects path-scoped common, language, and detected programming-language instructions at session start; complete semantic applicability remains an agent audit requirement.

Skill descriptions remain available for discovery, while full skill procedures load only for relevant tasks.

For Codex, start a new session in your project after installation. The global `AGENTS.md` directs Codex to read relevant shared instructions. Invoke a skill explicitly with its name, such as `$repository-orientation`, or let Codex select it from its description.

## 📦 Installation

### Installation from Source

#### GitHub Copilot

Install [Git](https://git-scm.com/) and [VS Code](https://code.visualstudio.com/) with the [GitHub Copilot Chat extension](https://marketplace.visualstudio.com/items?itemName=GitHub.copilot-chat), or install the Copilot CLI. The installer detects VS Code, Code - OSS, Code - Insiders, VSCodium, and the Copilot CLI, then links the shared library into `~/.copilot`.

#### OpenAI Codex

Install [Git](https://git-scm.com/) and [Codex](https://developers.openai.com/codex/quickstart/). The installer detects Codex and links the shared library into `~/.codex`, or into `$CODEX_HOME` when set.

#### All Supported Hosts

Clone this repository, then run the installer for your operating system from the clone root. It is idempotent: existing links are replaced, while real destination files or directories are moved to a `.backup` sibling.

On Linux or macOS:

```bash
bash scripts/install.sh
```

On Windows, run PowerShell:

```powershell
.\scripts\install.ps1
```

The installer detects each available host and installs it automatically. To install a host that is not detected, use `--all`, `--copilot`, or `--codex` with `install.sh`, or `-All`, `-Copilot`, or `-Codex` with `install.ps1`. Reload VS Code or start a new agent session afterwards, and keep the clone in place because every link points inside it.

## ⚙️ Configuration

Instruction files reside under `instructions/`. Each file starts with YAML frontmatter in which `description` identifies the relevant context and `applyTo`, when present, limits automatic application to matching paths.

The always-on common instructions direct each agent to read the `Locations.md` registry in its own home directory (`~/.copilot/Locations.md` for GitHub Copilot, `~/.codex/Locations.md` for Codex) before resolving any path or address, and to insert every item into an alphabetically ordered list, enumeration, or table at its alphabetical position.

The always-on [work directory instructions](instructions/common/common.work-directory.instructions.md) require the [work-directory](skills/work-directory/SKILL.md) skill. At task start the agent consults the repository's `.work/` directory when present; it stores temporary data, utilities, and reusable progress, decisions, context, and data there; it excludes the directory from Git through `.git/info/exclude`; and it never mentions the directory in any tracked file, commit, or publication, presenting information from it as standalone fact or attributing it to its original source.

The language instruction files activate for every file and require the `english-language` and `romanian-language` skills, whose compact dictionaries must be applied in full.

The [security instructions](instructions/common/common.security.instructions.md) activate for every file. They forbid secrets, personal data, system-specific details, and agent configuration details (names, paths, or invocations of skills, instructions, prompts, agents, or memories that the repository does not track) in any tracked or trackable file unless Git ignores it, and require the [leak-prevention](skills/leak-prevention/SKILL.md) scan before a file-changing task finishes and before any commit or publication.

Every skill file resides under `skills/<name>/SKILL.md` and begins with YAML frontmatter whose `name` equals the directory name and whose single-line double-quoted `description` is at most 1024 characters, the host's hard load limit.

Custom agents reside under [agents/](agents/). Token Saver and LiteLLM are opt-in and do not pin a model; select the desired model and reasoning effort prior to starting a session.

Skills reside under `skills/`. Their concise descriptions support task-based discovery; complete procedures load on demand. Each skill is self-contained: it holds its procedure, and where relevant its templates, rules, fidelity contract, validators, and references.

The [C# coding instructions](instructions/csharp/csharp.coding.instructions.md) retain universal conventions and explicitly require [csharp-code-quality](skills/csharp-code-quality/SKILL.md) for relevant API and analyser concerns, even without diagnostics. The instruction file supplies a direct-read alternative when skill invocation is unavailable; required contracts and stable compiler support take precedence over style preferences. The skill's rule catalogue contains one directive per C# rule in topic references, with security rules in the [C# security instructions](instructions/csharp/csharp.security.instructions.md).

The [java-code-quality](skills/java-code-quality/SKILL.md) skill applies to relevant Java API and analyser concerns, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per Java rule in topic references, with security rules in the [Java security instructions](instructions/java/java.security.instructions.md), which apply to every Java source file.

The [javascript-code-quality](skills/javascript-code-quality/SKILL.md) skill applies to relevant JavaScript API and analyser concerns, including promises, DOM and Node.js APIs, React and JSX, and accessibility, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per JavaScript rule in topic references, with security rules in the [JavaScript security instructions](instructions/javascript/javascript.security.instructions.md), which apply to every JavaScript source file.

The [kotlin-code-quality](skills/kotlin-code-quality/SKILL.md) skill applies to relevant Kotlin API and analyser concerns, including coroutines and Gradle Kotlin DSL build scripts, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per Kotlin rule in topic references, with security rules in the [Kotlin security instructions](instructions/kotlin/kotlin.security.instructions.md), which apply to every Kotlin source and script file.

The [Python coding instructions](instructions/python/python.coding.instructions.md) require [python-code-quality](skills/python-code-quality/SKILL.md) for Python edits and reviews, including async code, Django, AWS Lambda, and data science and machine learning libraries, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per Python rule in topic references, with security rules in the [Python security instructions](instructions/python/python.security.instructions.md), which apply to every Python source file.

The [github-actions-code-quality](skills/github-actions-code-quality/SKILL.md) skill applies to relevant GitHub Actions workflow and analyser concerns, even without diagnostics; explicit local instructions, the canonical workflow templates, and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per GitHub Actions rule in topic references, with security rules in the [GitHub Actions security instructions](instructions/gh-actions/gh-actions.security.instructions.md), which apply to every workflow and action metadata file.

The [Shell coding instructions](instructions/shell/shell.coding.instructions.md) require [shell-code-quality](skills/shell-code-quality/SKILL.md) for shell script edits and reviews, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per Shell rule in topic references, with security rules in the [Shell security instructions](instructions/shell/shell.security.instructions.md), which apply to every shell script.

The [xml-code-quality](skills/xml-code-quality/SKILL.md) skill applies to relevant XML document and configuration concerns, including Maven, Spring, Hibernate, Android, and web application descriptors, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per XML rule in topic references, with security rules in the [XML security instructions](instructions/xml/xml.security.instructions.md), which apply to every XML file.

The [html-code-quality](skills/html-code-quality/SKILL.md) skill applies to relevant HTML page and template concerns, including accessibility, ARIA roles and properties, keyboard focus, and obsolete markup, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per HTML rule in topic references, with security rules in the [HTML security instructions](instructions/html/html.security.instructions.md), which apply to every HTML file.

The [TypeScript coding instructions](instructions/typescript/typescript.coding.instructions.md) require [typescript-code-quality](skills/typescript-code-quality/SKILL.md) for TypeScript edits and reviews, including type assertions, unions, enums, promises, DOM and Node.js APIs, React and JSX, Angular, and accessibility, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per TypeScript rule in topic references, with security rules in the [TypeScript security instructions](instructions/typescript/typescript.security.instructions.md), which apply to every TypeScript source file.

The [rust-code-quality](skills/rust-code-quality/SKILL.md) skill applies to relevant Rust API and analyser concerns, including trait implementations, iterators, `async` code, and unsafe code, even without diagnostics; explicit local instructions and required contracts take precedence over its directives. The skill's rule catalogue contains one directive per Rust rule in topic references; the [Rust security instructions](instructions/rust/rust.security.instructions.md), which apply to every Rust source file, contain the Rust security conventions and define no security rules.

For example:

```yaml
---
description: "Use when writing or editing Python code. Covers imports, naming, string literals, comments, HTTP/requests, function structure, type hints, module structure, and blank line rules."
applyTo: "**/*.py"
---
```

Edit the Markdown body to personalise the guidance. Because the user-profile directories are linked to the repository, file revisions remain available without maintaining duplicate copies.

## 🔌 Integrations

| Integration | Compatibility | Purpose | Required |
|-------------|---------------|---------|----------|
| VS Code with GitHub Copilot Chat | User-profile prompt, custom-agent, hook, and skill discovery | Applies instructions, enforces the LiteLLM pre-execution gate, and exposes custom agents and on-demand skills | For Copilot |
| OpenAI Codex | Global `AGENTS.md` and user-level skill discovery | Reads the shared instruction library and exposes on-demand skills | For Codex |

## 🛡️ Privacy and Data

GitHub Copilot Memories does not collect, process, transmit, or persist user data, analytics, diagnostics, or telemetry.

For the detailed description of how the application handles privacy and personal data, see the [Privacy Statement](./PRIVACY.md).

## 🛠️ Development

### Requirements

- [Git](https://git-scm.com/)
- [Node.js](https://nodejs.org/), required by the instruction-gate hook tests
- [PowerShell](https://learn.microsoft.com/powershell/), required by the Windows installer
- [Python 3](https://www.python.org/downloads/), required by the template validators
- [PyYAML](https://pypi.org/project/PyYAML/), required only to parse workflow files during verification

### Setup

Clone the repository and run the installer described under [Installation](#installation). Only the verification commands below need the listed requirements.

### Test

Execute the instruction-gate hook tests:

```bash
node --test hooks/
```

Validate every governed GitHub document against its template:

```bash
for document in README.md ARCHITECTURE.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md PRIVACY.md ROADMAP.md; do
  python3 skills/github-md-template-fidelity/validate_github_md.py --force . "$document" "$document"
done
```

Validate a generated Steam Workshop page description against its template:

```bash
python3 skills/steam-workshop-page/validate_steam_workshop_page.py --force . path/to/workshop-description.bbcode
```

Validate the hook, installer, and validator scripts for syntax errors:

```bash
node --check hooks/litellm-instruction-gate.cjs
bash -n scripts/install.sh
python3 -m py_compile skills/github-md-template-fidelity/validate_github_md.py skills/github-actions-workflow/validate_github_actions.py skills/steam-workshop-page/validate_steam_workshop_page.py
```

Lint the shell scripts with [ShellCheck](https://www.shellcheck.net/):

```bash
shopt -s globstar nullglob
shellcheck **/*.sh --severity error
```

Lint the PowerShell scripts with [PSScriptAnalyzer](https://github.com/PowerShell/PSScriptAnalyzer):

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Include *.ps1, *.psm1, *.psd1 -Severity Error
```

### Continuous Integration

The [Verification workflow](.github/workflows/verification.yml) runs the tests and template checks on every push and pull request targeting `master`. The [Bash workflow](.github/workflows/bash.yml) lints the shell scripts, and the [PowerShell workflow](.github/workflows/powershell.yml) lints the PowerShell scripts. Reproduce them locally with the commands above before opening a pull request.

## ⚙️ GitHub Actions

| Workflow | Purpose | What it does |
|----------|---------|--------------|
| [Bash](https://github.com/hmlendea/github-copilot-memories/blob/master/.github/workflows/bash.yml) | Shell script linting | Lints every Bash script with ShellCheck at error severity |
| [PowerShell](https://github.com/hmlendea/github-copilot-memories/blob/master/.github/workflows/powershell.yml) | PowerShell script linting | Lints every PowerShell script with PSScriptAnalyzer at error severity |
| [Verification](https://github.com/hmlendea/github-copilot-memories/blob/master/.github/workflows/verification.yml) | Continuous verification | Runs the hook tests, validates every governed GitHub document and workflow file, and verifies skill frontmatter |

## 🗂️ Project Structure

The tracked project is content-focused. Instruction families are separated by language and concern so each file can define a narrow activation contract.

### Directories

| Directory | Purpose |
|-----------|---------|
| [agents/](agents/) | Opt-in custom agents for restricted-tool execution and semantic instruction-compliance audits |
| `codex/` | Global Codex instructions that select relevant files from the shared library |
| [hooks/](hooks/) | Runtime instruction-read enforcement used by the LiteLLM agent |
| `instructions/common/` | Shared coding, naming, error-handling, security and privacy, test-design, documentation, and skill-frontmatter principles |
| `instructions/csharp/` | C# language, project, testing, mapping, logging, MonoGame, and NuciXNA guidance |
| `instructions/gh-actions/` | GitHub Actions security guidance and security rules; the remaining GitHub Actions rules reside in the `github-actions-code-quality` skill |
| `instructions/git/` | Git safety rules that prevent autonomous state changes and destructive operations |
| `instructions/github/` | GitHub Actions workflow naming and documentation rules |
| `instructions/html/` | HTML security guidance and security rules; the remaining HTML rules reside in the `html-code-quality` skill |
| `instructions/java/` | Java security guidance and security rules; the remaining Java rules reside in the `java-code-quality` skill |
| `instructions/javascript/` | JavaScript security guidance and security rules; the remaining JavaScript rules reside in the `javascript-code-quality` skill |
| `instructions/kotlin/` | Kotlin security guidance and security rules; the remaining Kotlin rules reside in the `kotlin-code-quality` skill |
| `instructions/language/` | British English and Romanian terminology preferences for every file type |
| `instructions/markdown/` | Markdown structure and formatting conventions |
| `instructions/methodscript/` | MethodScript coding and style conventions; require the `methodscript` skill |
| `instructions/polyglot/` | PolyGlot dictionary conventions |
| `instructions/python/` | Python coding, error-handling, and security conventions and security rules; the remaining Python rules reside in the `python-code-quality` skill |
| `instructions/rust/` | Rust security conventions; the Rust rule catalogue, which defines no security rules, resides in the `rust-code-quality` skill |
| `instructions/shell/` | Shell coding, naming, error-handling, and security conventions and security rules; the remaining Shell rules reside in the `shell-code-quality` skill |
| `instructions/typescript/` | TypeScript coding, naming, style, and security conventions and security rules; the remaining TypeScript rules reside in the `typescript-code-quality` skill |
| `instructions/xml/` | XML security guidance and security rules; the remaining XML rules reside in the `xml-code-quality` skill |
| `scripts/` | Cross-platform installers for detected Copilot and Codex hosts |
| `skills/` | On-demand procedures, templates, validators, and references |

## 🏗️ Architecture

GitHub Copilot Memories separates file-scoped instructions from on-demand skills. Requirements interviews, issue triage, software design, refactoring, technical explanations, Playwright testing and search-discoverability audits load by purpose rather than on every code edit. API, deployment, web, mobile, model-system and repository-maintenance procedures likewise load on demand. [Game Development](skills/game-development/SKILL.md) selects guidance for the project's engine and the requested change. [UI Design Review](skills/ui-design-review/SKILL.md) uses focused references for art direction, design systems, interaction, game interfaces and rendered verification. Source-repository attribution and integration inventories reside in repository documentation, separate from standalone skill procedures. These integrations introduce no runtime dependency.

See the [Architecture Documentation](./ARCHITECTURE.md) for the system context, principal components, runtime processes, ownership boundaries, dependencies, constraints, and extension points.

## 🗺️ Roadmap

See [ROADMAP.md](./ROADMAP.md) for planned work and forthcoming changes.

## 📚 Documentation

The provenance records identify external concepts, their responsible procedures and deliberate exclusions.

| Resource | Description |
|----------|-------------|
| [Awesome Agent Skills Integration](docs/provenance/awesome-agent-skills.md) | Catalogue coverage, procedure placement and exclusions. |
| [Better Design Integration](docs/provenance/better-design.md) | Interface design concept placement and adaptation decisions. |
| [Game Development Catalogue Integration](docs/provenance/game-development.md) | Engine and discipline coverage, responsible procedures and exclusions. |
| [Reverse Engineering Skill Integration](docs/provenance/reverse-engineering.md) | Evidence-led artefact investigation concepts, placement and exclusions. |

## 🤝 Contributing

You are welcome to submit any suggestion, feedback, or modification to this project.

When doing so, please:
- Maintain cross-platform compatibility
- Preserve the existing public contract unless a breaking change is intentional
- Submit focused pull requests that conform to the existing code style
- Maintain your branch synchronised with `master`
- Revise the documentation when functionality changes
- Properly test all modifications, including edge cases and error conditions
- Include tests for additional or modified functionality
- Raise a new [issue](https://github.com/hmlendea/github-copilot-memories/issues) for problems or suggestions

See the [Contributing Guidelines](./CONTRIBUTING.md) for details on how to report issues, suggest enhancements, and submit changes.

## 📜 Code of Conduct

See the [Code of Conduct](./CODE_OF_CONDUCT.md) for the standards of conduct expected in all project spaces.

## 🙏 Acknowledgements

- [Agent Rules Books](https://github.com/ciembor/agent-rules-books/tree/893a88a6fce3a80c565bf39ac65021b43a8b2990) informed the guidance on software design, incremental delivery, refactoring and production resilience.
- [Agentic SEO Skill](https://github.com/Bhanunamikaze/Agentic-SEO-Skill/tree/445c46c268d947fac25c4b57d38aaf723129fe62) informed the search-discoverability procedures; [integration decisions](docs/provenance/seo-audit.md) document concept placement and corrections supported by primary sources.
- [AI Skills Collection](https://github.com/MarcoNasi/AI-Skills/tree/6b48f1990ab81923f9263cd3b10c9a55081b1953) informed the independently composed engineering procedures. Its custom licence credits HighMark-IT and [TRAE Agents](https://github.com/HighMark-31/TRAE-Agents); [source-topic placement and reuse constraints](docs/provenance/ai-skills-integration.md) distinguish concepts from excluded source implementations.
- [Awesome Agent Skills by Kodus](https://github.com/kodustech/awesome-agent-skills/blob/40b93f9d6dea66f019140eef72a569be0b11de08/README.md) informed the defensive modelling, evidence verification and related procedure refinements. See the [catalogue integration record](docs/provenance/awesome-agent-skills.md) for placement and exclusions.
- [Awesome Claude Corporate Skills](https://github.com/w95/awesome-claude-corporate-skills/tree/78dbc7c719920610d5b1c60bd13d9bb52d711c7a) informed the engineering-focused procedures and extensions to existing skills. Provider integrations, executable helpers and non-engineering procedures were excluded.
- [Awesome Gamedev Agent Skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/tree/38c4a0267b7fc7e454a53186992ba30d209f04ac) informed the game development procedure and extensions for interfaces, testing, performance and delivery. See the [catalogue integration record](docs/provenance/game-development.md).
- [Better Design](https://github.com/Moddingflow/better-design/tree/c373ad7fa122b8c0d63b1be756443cc93a56e71d) informed the art direction, design system, interaction and rendered-interface procedures; see [concept placement and adaptations](docs/provenance/better-design.md).
- [Matt Pocock's Skills](https://github.com/mattpocock/skills) served as inspiration and some concepts have been used to improve this repo.
- [Playwright Best Practices by Currents](https://github.com/currents-dev/playwright-best-practices-skill/tree/0b75b5835a87de1fdd202ba965f3bc5a27738fdf) informed the browser-testing procedures; [integration decisions and source licence](docs/provenance/playwright-testing.md) record all source-topic destinations and corrected examples.
- [TestDino Playwright Skill](https://github.com/testdino-hq/playwright-skill/tree/0560e624476a14b9e5de2a25ebc71a22cdc8a3fc) informed the additional browser testing and QA procedures; see the [source coverage and integration decisions](docs/provenance/playwright-testing.md#testdino-integration).
- [UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) supplies the interface review rules, pre-delivery checklist and audit script under the MIT licence, Copyright (c) 2024 Next Level Builder. Rule identifiers retain their original form.
- [UnitOneAI SecuritySkills](https://github.com/UnitOneAI/SecuritySkills), authored by unitoneai under the MIT licence, supplies the adapted agent security (1.0.2), API security and C#/.NET supplement (1.0.0), pipeline security (1.0.0), prompt injection (1.0.2), secrets management (1.0.1) and secure code review (1.0.0) procedures. Dependency scanning, SBOM analysis and CVE triage (1.0.0) are consolidated into supply-chain security.

## 🔒 Security

GitHub Copilot Memories does not host services, execute code, or process user data.

For information on reporting security vulnerabilities, see the [Security Policy](./SECURITY.md).

## 💬 Support

For support, please [open an issue](https://github.com/hmlendea/github-copilot-memories/issues).

## 💝 Project Engagement

Discovered a problem with GitHub Copilot Memories or have a suggestion for it? [Open an issue](https://github.com/hmlendea/github-copilot-memories/issues)!

If you find this project useful, consider [funding it](https://hmlendea.go.ro/funding) or starring ⭐️ it on GitHub!

[![Donate](https://raw.githubusercontent.com/hmlendea/readme-assets/master/donate_generic.png)](https://hmlendea.go.ro/funding)

## 📄 License

This project is being distributed under the `GNU General Public License v3.0`.
See [LICENSE](./LICENSE) for additional information.
