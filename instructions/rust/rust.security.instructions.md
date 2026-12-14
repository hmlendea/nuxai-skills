---
description: "Use for Rust security, sensitive data, personal data, masking, logs, exception messages, telemetry, secrets, or configuration values."
applyTo: '**/*.rs'
---
## Rust

### Security
- Never disclose sensitive data in logs, panic and error messages, or telemetry without masking it. This includes PAN/card numbers, CVV, passwords, keys, tokens, connection strings, and personal data, including names, e-mail addresses, phone numbers, postal addresses, IP addresses, and account identifiers; exclude or mask these fields in `Debug` and `Display` implementations.
- Never hardcode secrets, connection strings, or machine-specific paths in source code or tracked configuration files (`.env`, `.cargo/config.toml`, `Cargo.toml`, `config/*.toml`). Read them at runtime from environment variables (`std::env::var`) or a secret store; tracked files retain only substitute values.

### Credential Flow and Logging
- Treat every value and every error produced by `std::env::var`, a secret store, a credential file, or an authentication API as tainted. Never interpolate a tainted value or its error into `eprintln!`, `println!`, `log`/`tracing` macros, `panic!`, `assert!`, `assert_eq!`, `expect`, `unwrap`, or a propagated `String` error that is later logged.
- When a credential lookup fails, log a static, credential-free message that names the failure (for example "could not resolve SSH credentials") and keep the variable name only where it is not itself sensitive. Handle the error with `match` or `if let`; do not forward the lookup error's own text.
- Never let a secret-bearing struct rely on the derived `Debug`. Implement `Debug` manually with a redacted field (`map(|_| "<redacted>")`), keep `#[derive(Clone, PartialEq)]` only, and add a test asserting the rendered `Debug` output contains neither the secret value nor its length-bearing placeholder-free form.
- Keep the sink-side rule in tests as well: an assertion may check that an error message *mentions a variable name*, but must not format the error itself as the assertion message when the error may carry a secret. Assert on a boolean or a boolean-producing expression instead.
- Prefer a typed error (`enum`) over `String` for credential failures so the payload cannot be logged accidentally, and keep the tainted value out of the error variant entirely.
- Before completion, grep the touched code for `eprintln!`, `panic!`, `assert` with `{}`/`{error}`/`{message}` placeholders, and `expect(`/`unwrap(` on credential results, and confirm no sink consumes the value returned by the lookup.

### Security Rules

One directive per Rust security rule. Thresholds reflect the strictest values.

The Rust rule set defines no security rules; every Rust rule resides in the [rust-code-quality](../../skills/rust-code-quality/SKILL.md) skill.
