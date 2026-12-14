# Interaction, Content And Motion

Consult the relevant section when creating an operation or revising its states, copy, uploads or transitions.

## Specify The Operation

For an isolated correction, record the affected interaction, preserved contract and verification. For a novel operation or coordinated component revisions, record the audience, principal scenario, inputs, observable result, failure and retry, Back or Cancel, supported platforms and evidence required for acceptance. This record need not be a separate file or introduce an approval requirement.

- Use buttons for commands, links for navigation and persistent associated labels for fields. Preserve native submission and keyboard operation. Give controls accessible names and visible focus indicators. Distinguish focus from selection; disclose the current state programmatically. For modal dialogs, define initial focus, permitted dismissal, containment and return focus.
- Specify only applicable states. For asynchronous search, distinguish initial, pending, no results, stale results and service error. Disregard obsolete responses. For submission, prevent duplicates, preserve correctable input and communicate the confirmed result or the next corrective action. Do not confuse an unsuccessful request with an empty result.
- Provide undo, review or confirmation in proportion to the consequence, and meet applicable requirements for consequential submissions. Do not require confirmation for routine reversible changes. Identify prototypes and simulated data; never present a simulated result as a completed operation.
- Use instructions where they communicate information that is otherwise unavailable, such as a restriction or how to correct an error. Omit unused description regions without disrupting accessible relationships or spacing. Announce consequential status changes without relocating focus or repeating every cosmetic change.

## Present Asynchronous States

- Provide prompt response in the initiating control for a pending action; prevent duplicate activation without obscuring neighbouring actions. Preserve usable content while refreshing where feasible.
- For a perceptible initial wait with a known layout, reserve the final dimensions and use a representative skeleton. Use determinate progress only when it can be measured. Reserve a full-screen loading surface for genuine bootstrap when no useful interface can be presented; indicate real stages and provide applicable failure, retry or offline conduct. Never impose a delay for a transition.
- Verify with delayed and unsuccessful responses. Confirm that completed content replaces the pending state without unexpected movement, focus loss or repeated announcements.

## Accept Files And Support Reordering

- For affected uploads and imports on platforms with file dragging, include a discoverable drop surface and a native file selector. On touch-first or unsupported platforms, use selector wording without implying drag support. Support paste where suitable to the operation.
- State accepted types, count and size limits prior to selection. Represent applicable idle, drag-over, rejected, pending, completed and failed states in text or other non-colour cues. Use one validation path for selection and drop, retaining authoritative validation at the receiving boundary. Report per-file results where several files have independent outcomes.
- Verify unsupported type, excessive size, multiple files, cancellation and retry with synthetic files. Confirm that pointer movement between child elements does not cause flicker and an off-target file drop does not navigate away or lose input. Scope event processing to the relevant interface and preserve unrelated drop operations.
- For user-controlled order, provide an operable non-drag single-pointer alternative and keyboard operation. Do not introduce manual reordering where order is computed. Preserve focus and communicate the resulting position.

## Handle Credential Fields

Consult this section for any password, passphrase, PIN, recovery-code, token or one-time-code field.

- Render an obfuscated credential as a fixed run of bullet characters, twelve unless the design system specifies another count, never one bullet per stored character. A length-proportional mask discloses the value length through rendered width. Keep the width equal in the obfuscated and revealed states so revealing does not shift layout.
- Provide a show and hide toggle as an icon button with an accessible name and a programmatic pressed or checked state, inside or adjacent to the field, reachable by keyboard. Use an eye glyph to reveal and a struck-through eye to conceal, drawn from the same vector icon set as the rest of the interface.
- Default to the obfuscated state on every render. Never persist a revealed state across navigation, re-render, list virtualisation or session restoration, and reveal at most the field being edited.
- Toggle without submitting, clearing, reformatting or losing caret or selection, and preserve the entered value across the toggle. Keep the field compatible with password managers, paste and autofill: reveal is a visual state only and never changes the transmitted value, the stored value or any log entry.
- Verify reveal, conceal, autofill, paste, keyboard-only toggling and the restored obfuscated default after a route change or reload.

## Treat Motion As A Component State

- Give input an immediate visible response without delaying activation. Use the design system's press, focus and progress treatment. Use motion for causality, orientation, a change in value or another named purpose; an instant state change is appropriate when motion contributes nothing.
- Share duration and easing by role. Prefer compositor-friendly transformations and opacity on the web where appropriate; measure any transition that changes layout. Keep transitions interruptible and resolve rapid reversals, cancellation and the final state independently of animation-completion events. Never animate every property by default.
- For reduced motion, suppress non-essential displacement, scaling and parallax while preserving the visible response, information and result. Review anything that moves while idle. Pause non-essential effects when offscreen or inactive, and provide applicable pause, stop or conceal controls. Verify applicable flashing limits.
- Observe the transition at normal and slowed playback where available. Exercise rapid repeated input, cancellation, reduced motion and a representative slower device. Use a recording, trace or directly observed transition rather than treating a still image as motion evidence.
