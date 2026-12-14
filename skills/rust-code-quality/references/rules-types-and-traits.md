# Rust Rules: Types And Traits

One directive per Rust rule in this area. Explicit local instructions prevail; see the [rule catalogue](../SKILL.md#rule-catalogue) for precedence notes.

- Ensure accessor and mutator methods access the field their name designates; `fn name(&self)` returns `self.name` and `fn set_name(&mut self, name: String)` assigns `self.name`, never another field.
- Never implement `PartialOrd` manually while deriving `Ord`; derive both, or implement `partial_cmp` as `Some(self.cmp(other))`.
- Never implement `PartialEq` manually while deriving `Hash`; derive both, or implement both manually so that equal values produce equal hashes.
- Never implement both `Borrow<str>` and `Borrow<[u8]>` on a type that implements `Hash`; `str` and `[u8]` hash differently, so hash-based collections produce inconsistent results.
- Never call `self.to_string()` or format `self` within a formatting trait implementation, for example `Display::fmt`; it recurses until the stack overflows. Format the fields instead.
- Never define an inherent `to_string(&self)` method on a type that implements `Display`; it shadows `ToString::to_string`. Rely on the `Display` implementation.
- Never apply `#[inline]` to trait method declarations without a default body, where it has no effect; place it on the implementations.
- Never hash a unit value, for example `().hash(&mut state)`; hash a distinguishing value instead, for example `0_u8`.
- Never compare unit values, for example `assert_eq!(reset(), clear())` where both functions return `()`; the comparison is invariably true. Compare the intended values.
- Never assign discriminants outside the `i32` interval to enumerations with `#[repr(isize)]` or `#[repr(usize)]`; they truncate on 32-bit platforms. Use `#[repr(i64)]` or `#[repr(u64)]` instead.
- Never derive `Debug` on a type that holds a secret (a password, token, private key, or any value returned by `std::env::var` or a secret store); the derived implementation prints the field verbatim wherever the value is logged or included in a panic message. Implement `Debug` manually via `debug_struct` and emit a redacted placeholder such as `.map(|_| "<redacted>")` for the secret field, keeping `Clone`/`PartialEq` derives only as needed, and add a test that the formatted output does not contain the secret value.
- Never format `self`, an error, or a container of a secret-bearing value inside `Display` or `Debug` by calling `to_string()` or `{}`/`{error:?}` on it; format the constituent safe fields instead, so the secret never reaches a log or panic sink.
- Never format a secret-bearing value or its error into an assertion or panic message with `{error}`, `{joined}`, `{debug}`, `"{spec:?}"`, or by feeding an `expect_err` result back into `assert!`/`assert_eq!`; assert on a boolean payload-free expression instead (for example `assert!(err.contains(NAME))`), and treat any remaining formatted placeholder on a tainted value as a defect.
