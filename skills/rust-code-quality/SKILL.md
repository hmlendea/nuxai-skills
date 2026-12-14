---
name: rust-code-quality
description: "Use when editing or reviewing Rust imports and attributes, literals, control flow, comparisons, trait implementations (`PartialEq`, `Ord`, `Hash`, `Display`), accessors, function parameters, numeric casts, overflow, bit masks, regular expressions, vectors, slices, and iterators, `async` code and lock guards, unsafe code, raw pointers, `transmute`, `MaybeUninit`, I/O, `OpenOptions` and file permissions, serde visitors, or analyser diagnostics, and to apply the complete Rust rule catalogue: naming and layout, control structures, types and traits, functions and parameters, strings and numbers, collections and iterators, concurrency and async, unsafe code and memory, and platform APIs. Preserves trait-consistency, arithmetic-overflow, memory-safety, and I/O-completeness requirements even without analyser diagnostics."
---

# Rust Code Quality

Apply each relevant section prior to editing and verify it prior to completion. These are preventive requirements, not merely responses to analyser diagnostics. Do not refactor unrelated code or install analysers solely for this checklist.

Use the [coding instructions](../../instructions/common/common.coding.instructions.md), [naming instructions](../../instructions/common/common.naming.instructions.md), and [error-handling instructions](../../instructions/common/common.error-handling.instructions.md) for universal conventions and compatibility precedence, and the Rust [security instructions](../../instructions/rust/rust.security.instructions.md) for Rust security conventions. Load them if absent from context. Required external contracts and supported stable syntax take precedence; report exceptions rather than silently weakening a rule.

### Credential Flow

A credential source is tainted from the moment it is read: any value or error from `std::env::var`, a secret store, a credential file, or an authentication API must never reach a log, panic, or assertion sink.

1. Never interpolate a tainted value, its error, or a struct containing it into any message — `eprintln!`/`println!`, `log`/`tracing` macros, `panic!`, `assert!`/`assert_eq!` messages, `expect`/`unwrap` messages, or a logged `String` error. Any formatting of the derived signal into a message is a sink (`{error}`, `{joined}`, `{debug}`, `"{spec:?}"`, a formatted `expect_err` result), even when guarded by a boolean check. Log a static, credential-free message and handle the error with `match`/`if let` without carrying the lookup error's own text.
2. Never derive `Debug` on a secret-bearing type; implement `Debug` manually with a redacted field such as `.map(|_| "<redacted>")`, and add a test that the formatted output omits the secret value. Never format the whole secret-bearing value with `{x:?}` without that redaction in place.
3. In tests, assert on booleans with no formatted payload: `assert!(err.contains(NAME))` is acceptable, `assert!(..., "{error}")` and `assert_eq!` on the secret value are not.

## Rule Catalogue

The `references/rules-*.md` files contain one directive per Rust quality and reliability rule (81 rules); the [security instructions](../../instructions/rust/rust.security.instructions.md) contain the Rust security conventions and define no security rules (0 rules). Load every reference whose topic the change touches, and the security instructions for any security-relevant change.

- Precedence: explicit local instructions and required external contracts prevail over a catalogue directive. Report each conflict instead of silently selecting a policy.
- Markers: **Local precedence** records a local deviation.
- Known deviations: none. No Rust rule conflicts with an explicit local instruction.

| Concern | Threshold |
| --- | --- |
| Function parameters | At most 7 per function |
| Cognitive Complexity | At most 15 per function |

| Topic | Reference |
| --- | --- |
| Wildcard imports, lint attributes on `use` and `extern crate` items, superfluous semicolons, invisible Unicode characters, abbreviated field initialisation, array element commas | [rules-naming-and-layout.md](references/rules-naming-and-layout.md) |
| Ineffective expressions, immediately returned bindings, self-assignment, single-iteration loops, invariable `while` conditions, floating-point counters, identical operands, repeated conditions, gratuitous boolean terms, `match` arm case, swaps, invariably panicking `unwrap()`, Cognitive Complexity | [rules-control-structures.md](references/rules-control-structures.md) |
| Accessors and mutators, `PartialOrd` and `Ord`, `PartialEq` and `Hash`, `Borrow` implementations, recursive formatting traits, inherent `to_string`, `#[inline]` on trait declarations, unit values, `#[repr]` discriminants, secret-bearing `Debug` redaction | [rules-types-and-traits.md](references/rules-types-and-traits.md) |
| Parameter counts, pointer parameters and `unsafe fn`, `&mut` returns from immutable references | [rules-functions-and-parameters.md](references/rules-functions-and-parameters.md) |
| `String::to_string`, regular expressions, mathematical constants, redundant casts, literal suffixes, `splitn`, modulo by one, erasing operations, overflow and underflow checks, bit masks, predetermined, redundant, and contradictory comparisons, clamping | [rules-strings-and-numbers.md](references/rules-strings-and-numbers.md) |
| `vec!` initialisation, `clear()` versus `resize`, constant indexes, reversed intervals, `next()` in `for` loops, `skip(0)`, `step_by(0)`, infinite iterators, sort key closures | [rules-collections-and-iterators.md](references/rules-collections-and-iterators.md) |
| Unawaited futures in `async` blocks and functions, lock guards bound to `_` | [rules-concurrency-and-async.md](references/rules-concurrency-and-async.md) |
| Null pointers, zero-sized pointer arithmetic, `transmute`, null references and function pointers, `MaybeUninit`, `set_len`, `mem::uninitialized` and `mem::zeroed`, `size_of` element counts, slice pointer casts | [rules-unsafe-and-memory.md](references/rules-unsafe-and-memory.md) |
| Partial reads and writes, `read_line` newlines, `env!` and `option_env!`, `OpenOptions`, Unix permissions, serde visitors | [rules-platform-apis.md](references/rules-platform-apis.md) |

## Verification

- Review every applicable section and rule reference, not just the reported diagnostic.
- Execute existing focused `cargo check`, `cargo clippy`, `cargo test`, analyser, and regression checks for the changed code; retain Cognitive Complexity <= 15 and parameter counts <= 7.
- Verify trait consistency, arithmetic overflow, unsafe code soundness, and I/O completeness where affected. Report unexecuted checks and unresolved diagnostics; do not present static inspection as runtime verification.
- Verify the credential flow: grep for `eprintln!`, `panic!`, any `assert*` with a `{}`/`{error}`/`{joined}`/`{debug}`/`{x:?}` placeholder, and `expect(`/`unwrap(`/`expect_err(` on credential results; confirm no sink consumes a tainted value, and every secret-bearing `Debug` is manually redacted and covered by a test.
