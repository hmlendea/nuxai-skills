---
description: "Use for all terminal execution. Prohibits interactive prompts for secrets, credentials, consent, or elevated privilege in agent-run commands."
applyTo: "**"
---

# Terminal Safety

## Non-Interactive Execution

- Prior to executing any terminal command, determine whether the command would prompt interactively for a password, passphrase, token, API key, credential, confirmation, consent, elevated privilege, or any other secret or sensitive input. If a prompt of that type is possible, the command is prohibited in agent-run form.
- Never execute a command that prompts for a secret or sensitive input. Never supply, request, or solicit a secret on the user's behalf via stdin, an environment variable, a command-line argument, a pipe, a file, an expect script, or interactive terminal input. Never pipe an interactive command via a filter that conceals a prompt.
- Never execute `sudo` or `su` without the non-interactive flag (for example `sudo -n`); never use `sshpass`, an interactive shell, or a REPL that requires typed input in an agent-run terminal. Never request a secret via an ask-questions prompt or terminal input channel.
- Require non-interactive mode explicitly wherever the tool supports it, with flags or environment variables that terminate immediately instead of prompting: for example `apt-get -y` with `DEBIAN_FRONTEND=noninteractive`, `ssh -o BatchMode=yes`, `GIT_TERMINAL_PROMPT=0`, and the equivalent `--yes`, `--no-input`, or batch-mode option of the tool in use.
- Prefer a previously authenticated, non-interactive alternative where one exists, for example an existing SSH agent, credential helper, keychain, cloud credential provider, or a token previously placed in the environment. Never print the credential value.
- If secret input, elevated privilege, licence acceptance, package consent, or interactive confirmation is unavoidable, terminate execution prior to launching the command. Present the exact command for the user to execute interactively in the user's own terminal, stating that the secret is read locally and is not printed. Repeat the prohibition in the handoff.
- If a command unexpectedly prompts for a secret or sensitive input, terminate it immediately, transmit no input, and report the blocker: the command, the prompt produced, and the non-interactive alternative or manual step presented to the user.
- Apply an identical prohibition to scripts authored for agent execution: scripts terminate immediately on a credential or consent prompt (`sudo -n`, `BatchMode=yes`, `GIT_TERMINAL_PROMPT=0`, `DEBIAN_FRONTEND=noninteractive`, explicit `--yes` flags, `set -euo pipefail`) and never read a password or secret interactively.
- This prohibition applies in every mode, including autopilot and auto-approve execution. A cancelled terminal command awaiting a secret is a defect, not a successful handoff.
