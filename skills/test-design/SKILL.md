---
name: test-design
description: "Use for test design, test-driven development (TDD), defect correction and test revision. Covers contracts, boundaries, interactions, assertions, coverage, determinism and game simulation verification."
---

Design tests from observable contracts, domain invariants, changed lines and reachable control flow.
- Consult [test-values](../test-values/SKILL.md) for fixtures in every language or technology; prefer its values to invented ones. Distinguish intentionally invalid input from a partial fixture: supply valid defaults for fields immaterial to the case rather than weakening a production type.
- Cover success and failure, guards, state transitions, exceptions, fallbacks, side effects, retries, cancellation, timeouts, stale state, repeated calls, and dependency failures when relevant.
- Boundaries: immediately below, at, and above each representable numeric, temporal, length, or interval limit.
- Inputs: relevant absent/null, vacant, cardinality, sign, extrema, overflow, duplicate, order, whitespace, case, Unicode, malformed, and large-value classes.
- Defect correction: observe the intended regression failure prior to correction and a pass afterwards; exercise the nearest observable boundary.
- Failure assertions: for each consequential effect, assert that a failure does not produce it, not merely that the successful operation completes. A test proving the ordinary sequence completes is insufficient when an outage, retry, or restart could produce a later, unrequested effect.
- Assert complete results: values, errors, state, persistence, events, dependency calls, and prohibited-side-effect absence. Do not assert internals or trivial accessors.
- Parameterise cases with identical preparation, execution sequence and expectations; separate materially different cases. Every case must detect a distinct plausible defect.
- Aim for complete affected branch coverage; inspect omissions and justify any intentionally untested reachable branch.
- CI runners may not provide a TTY, console buffer geometry, cursor position, redirectable stdin/stdout or fixed `ConsoleColor` values after redirection. Guard assertions (`Console.BufferWidth > 0 && Console.BufferHeight > 0`, `!Console.IsInput/OutputRedirected`) or assert parity with the equivalent `System.Console` call on interactive and headless hosts. Never pass presumed fixed console dimensions as arguments to console APIs.
- Isolate tests and ensure deterministic results. Control time, randomness, locale, environment, scheduling and external dependencies. Unit tests use no real networks or delays; integration and end-to-end tests may exercise authorised, isolated services when the transport or integration is the contract. Prohibit uncontrolled external dependencies, ordering dependencies and residual state.

## Name And Place Tests

- Name each fixture after one production subject, API resource, or explicit cross-cutting contract, followed by `Tests`.
- Put a test in the narrowest existing fixture that owns its subject. Split mixed-resource fixtures rather than creating catch-all names such as `AdditionalApiTests`, `ExtraTests`, `MiscellaneousTests`, or `CommonApiTests`.
- Name a new fixture for the contract it covers, never for the fact that cases are new, supplementary, expanded, or miscellaneous.

## Select The Test Boundary

- Select the least expensive test that exercises the responsible production contract: unit tests for isolated computation, API tests for transport and persistence, browser component tests for local interactions, and end-to-end tests for critical integrated journeys.
- Use distinct coverage dimensions rather than universal percentages for test types. A component test does not establish server persistence; an API test does not establish browser navigation, accessibility or session enforcement.
- For an end-to-end claim, preserve the application's relevant internal integration. Substitute uncontrolled third-party systems at their external boundary; controlled interface tests may substitute the application's API to exercise exceptional states, but label that reduced scope.
- Validate substitute responses using the real schema or an authorised contract check. A successful test of an invented response does not establish provider compatibility.
- Use factories with valid defaults and explicit variants. Record a reproducible random seed when generation is necessary, and isolate mutable records by execution and concurrent participant. Cleanup must address only resources created by that execution.
- For Playwright implementation, load [Playwright Testing](../playwright-testing/SKILL.md); its browser APIs and lifecycle procedure supplement these general design decisions.
- For consumer contracts, component interactions, snapshots or mutation checks, consult [Contract And Quality Checks](references/contract-and-quality-checks.md).

## Derive Cases From Requirements

- Use equivalence classes for input categories, boundary values for limits, a decision table for interacting rules, and a transition table for stateful operations. Use a risk-ranked combination set when exhaustive coverage is impracticable; exercise critical combinations explicitly.
- Map requirement and case identifiers to the responsible test boundary, observable expectation and retained manual checks. Resolve contradictory requirements prior to encoding an assertion; prioritise consequential errors and frequently exercised operations.

## Verify Game Simulation And Delivery

- Control simulation time, random seed and input sequence. Test rules and saved-state migrations without a renderer, then verify engine integrations in a representative scene with imports complete. Wait for an observed engine event or the applicable tick, not an arbitrary delay.
- Assert state transitions and consequences. Include collision and input at relevant frame rates, repeated scene transitions, rejected operations and saved-state recovery. For multiplayer, use authorised peers and distinguish host, client and late-join assertions.
- Run the intended player for claims concerning rendered output, real input, audio, platform lifecycle or exported assets. Record the engine version and platform; report a compile-only or headless result as limited evidence.

## Test-First Development

Agree on the public operation and its most important observable result. For each distinct result:
1. **Red:** exercise one vertical slice via the public interface; observe the intended assertion failure, not a fixture or compilation error.
2. **Green:** implement only what satisfies that contract. Prefer real in-process collaborators; substitute at an external boundary, not between private functions.
3. **Refactor:** improve the implementation with the suite passing. Repeat for the next result rather than preparing an entire suite for a speculative interface.
