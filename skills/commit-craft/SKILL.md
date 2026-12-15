---
name: commit-craft
description: "Use when a working tree holds mixed modifications, or prior to composing a commit series or pushing. Covers logical grouping, staged-secret gating, subjects derived from the git log (branch-prefixed, sentence-case by default), and series verification."
---

Compose reviewable commits from a mixed working tree. Staging, committing, pushing, and any history rewrite remain user-authorised operations; prepare the series, propose the commands, and execute only what the user requests. The authorisation rule below governs this boundary and admits no implied exception.

## Authorisation: Suggestion Is Not Execution

- Never perform an actual `git commit` unless the user explicitly requested that commit in the current request — a direct instruction to commit, to create a commit, or an unambiguous approval of specific content presented for committing. No other wording constitutes that request.
- A request to suggest, draft, propose, or review a commit message or title is a request for text in the chat only. It does not authorise staging, committing, amending, pushing, or any other Git history or index operation, and the response must contain the suggestion without performing any of them.
- The same applies to requests to prepare, plan, or verify a series, group changes, or report staging commands: propose them, do not execute them.
- Permission for one operation is permission for that operation only. An explicit request to commit does not authorise a push, an amend, or a further commit; each requires its own explicit request.
- Where explicit authorisation is absent or ambiguous, treat the request as suggestion-only and state that no commit was performed. When in genuine doubt whether a commit was requested, request clarification rather than committing.

## Grouping

- Never stage the entire tree on a mixed working tree; stage each group by path or hunk.
- Group by logical change: manifest with its lockfile, pure relocations, formatting-only files, each module with its tests, then documentation and continuous-integration configuration.
- Flag a file that mixes formatting with functional hunks, and a relocation whose callers' import modifications sit in another group, since that commit would not build.

## Staged-Secret Gate

Scan the added lines of what is staged, prior to composing the message, using the `leak-prevention` skill, for:
- provider-shaped tokens and credential prefixes;
- high-entropy values assigned to secret, key, token, or password names;
- sensitive paths (environment files, key material, state files, credential stores);
- personal data and system-specific details (home or profile paths, usernames, hostnames, private addresses, git identity, internal names);
- agent configuration details (names, paths, or invocations of skills, instructions, prompts, agents, or memories that the repository does not track);
- conflict markers.

Apply the same check to the commit message, branch name, and any pull request text.

Present findings redacted. Waive a false positive only through a recorded path or fingerprint with a rationale. A blocked gate is a stoppage: extract the value and load it at execution time, and never bypass the gate. A published secret is rotated first, since deleting it in a later commit leaves it in the history.

## Message

- Derive the form from evidence: inspect `git --no-pager log --oneline` (for example, the latest 30 subjects) and follow the repository's existing conventions where they are consistent. Where the log shows no consistent form, apply the default below. The log derivation determines only the structural form (prefix, conventional-commit type, or unprefixed); it never waives the content rules in the next bulleted items. In particular, a past-tense or nominal style found in the log does not make past tense or a nominal statement acceptable.
- Default subject: `[branch]: [message]`, where `branch` is the current branch name (from `git branch --show-current`) and the bracketed prefix is literal, for example `[master]: Create the Rust skill`. Omit the prefix only where the log establishes an unprefixed form, or where the repository tooling rejects it; every other rule below still applies without the prefix.
- Message: an imperative statement, in sentence case and beginning with an uppercase letter (for example, `Create`, not `Created` or `Creation`); at most 72 characters for the entire subject including any `[branch]:` prefix (or conventional-commit type), without a trailing full stop. A subject that can only fit by exceeding that limit, or by using a non-imperative form, must be shortened or its detail moved to the body; the limit and the imperative form are never relaxed.
- The whole message, subject and body, is subject to the `english-language` skill: British spelling and its contextual vocabulary rules, applied to every word.
- Blank line, then a body stating why the modification is necessary for any change of substantial size or width; the diff already states what changed.
- Declare a breaking change explicitly where consumer conduct is affected, in the form the repository uses; where the log establishes none, use a `BREAKING CHANGE` trailer in the body instead of a `!` marker, since the default prefix leaves no position for the latter.
- Reject a vague subject, an overlong subject, a missing body on a wide modification, any work-in-progress commit, and any subject that departs from the derived or default form without cause recorded in the proposed series.

## Series Verification

- Each commit must build in isolation, and its tests must accompany the modification.
- Retain conventional-commit or any other established form only where the repository already follows it; otherwise use the default derived above.
- Report the planned series with its staging commands, the gate outcome, and the verification performed. Rewrite unpublished history only. Proposed commands are reported for the user to run or approve; they are executed only under the authorisation rule above.
