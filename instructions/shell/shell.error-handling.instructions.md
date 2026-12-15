---
description: "Use when writing or editing Bash or shell scripts. Covers exception handling."
applyTo: "**/*.sh"
---
## Bash & Other UNIX Shells

### Safety
- Always add `set -euo pipefail` at the top of every non-interactive script. This causes the script to exit immediately on any error (`-e`), treats unset variables as errors (`-u`), and propagates failures via pipelines (`-o pipefail`).
- Never prompt interactively for a password, passphrase, token, credential, confirmation, consent, or elevated privilege in a script intended for agent execution. Require non-interactive mode explicitly (`sudo -n`, `ssh -o BatchMode=yes`, `GIT_TERMINAL_PROMPT=0`, `DEBIAN_FRONTEND=noninteractive`, explicit `--yes` flags) so the script terminates immediately instead of prompting, and never read a secret interactively.

### Error Handling
- Print error messages to stderr: `echo "[ERROR] Message goes here." >&2`.
