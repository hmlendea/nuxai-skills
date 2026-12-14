---
name: ui-design-review
description: "Use when designing, redesigning, reviewing or repairing web, mobile, desktop or game interfaces. Covers art direction, DESIGN.md, design tokens, layout geometry, responsive design, typography, navigation, charts, forms, interface copy, uploads, loading states, motion, accessibility, HUDs, gamepad focus, input prompts, subtitles and rendered verification."
---

# UI Design Review

Design and assess interfaces in order of user impact. Evaluate whether the operation works, whether the interface is accessible, and whether its visual direction is coherent. Ground defects in observations.

## Invocation

Apply when the request concerns:
- designing a page, screen or component, or establishing its visual system;
- auditing accessibility, responsiveness, consistency or visual quality;
- repairing overflow, undersized controls, unclear states or poor contrast;
- implementing navigation, motion, responsive layout, charts, form responses or an in-game HUD, menu or prompt.

Do not apply to non-interface changes. Keep an audit non-mutating apart from review artefacts; a design plan does not implement changes. An isolated repair preserves the established identity and does not expand into a redesign.

## Rule Priorities

Proceed in priority order. Consult the [full rule set](references/quick-reference.md) when a category requires detail. Web measurements in this table do not replace platform guidance for native or game interfaces.

| Priority | Category | Impact | Key requirements | Anti-patterns |
|---|---|---|---|---|
| 1 | Accessibility | Critical | Applicable contrast thresholds, text alternatives, keyboard navigation, accessible names | Concealed focus, unnamed controls |
| 2 | Touch and interaction | Critical | Prompt visible response, platform-appropriate hit areas and spacing | Hover-only interactions, undersized controls |
| 3 | Performance | High | Modern image formats, lazy loading, reserved space, layout stability | Layout thrashing, cumulative layout shift |
| 4 | Style selection | High | Product-appropriate style, consistency, vector icons | Mixed flat and skeuomorphic styling, emoji as icons |
| 5 | Layout and responsiveness | High | Mobile-first breakpoints, viewport declaration, no horizontal scroll | Fixed pixel containers, disabled zoom, horizontal scroll |
| 6 | Typography and colour | Medium | 16 px base, 1.5 line height, semantic colour tokens | Body text below 12 px, grey on grey, raw hex values in components |
| 7 | Animation | Medium | Purposeful, interruptible motion with a reduced-motion alternative | Blocking input, gratuitous movement, uniform timing |
| 8 | Forms and feedback | Medium | Visible labels, errors adjacent to the field, helper text, progressive disclosure, credential fields obfuscated to a fixed bullet count with an eye-icon reveal toggle | Placeholder-only labels, errors only at the top, overwhelming upfront, length-proportional credential masks, credential fields without a reveal toggle |
| 9 | Navigation | High | Predictable back behaviour, five or fewer bottom destinations, deep linking | Overloaded navigation, broken back behaviour, no deep links |
| 10 | Charts and data | Low | Legends, tooltips, accessible colour | Colour as the sole carrier of meaning |

## Procedure

### Step 1: Establish Context

1. Establish the audience, operation, stack, platform, input methods, themes and reading direction. Inspect the project manifest or equivalent rather than presuming a toolkit. Define the supported sizes and the result, failure and recovery to verify.
2. Read the applicable `DESIGN.md` or established design-system record in full. Without one, inherit the existing code tokens and components. Preserve the brand and unrelated revisions; resolve conflicts in favour of functionality and accessibility with the smallest necessary deviation.
3. If an interface exists, observe its current render and operation before tracing component implementation. Use prior captures or source only when the runtime is unavailable; distinguish them from current observations.

### Step 2: Establish The Design Decisions

- For creation or redesign where identity is in scope, use [Art Direction And Page Composition](references/art-direction.md). Derive alternatives from the product and compose for the visitor's purpose; do not impose a house style by default.
- For a shared design decision or alignment defect, use [Design Systems And Layout Geometry](references/design-system.md). Reuse semantic tokens; when an additional role is justified, revise its documentation and implementation together. Measure rendered geometry instead of adjusting isolated offsets.
- For an altered operation, state, upload or transition, use [Interaction, Content And Motion](references/interaction-design.md). Specify observable success and recovery, use accessible controls, and preserve response and state under reduced motion.
- For a HUD, game menu, subtitle or input prompt, use [Game Interfaces](references/game-interfaces.md). Define the relevant player states, input modes and viewing conditions prior to applying layout or interaction rules.

### Step 3: Run The Applicable Automated Checks

Run the applicable project checks. For web surfaces, when Playwright is available, use the [bundled audit](scripts/design-audit.mjs) for viewport screenshots and a heuristic report prior to manual verification:

```bash
node skills/ui-design-review/scripts/design-audit.mjs --url http://localhost:3000 --out audit-output
node skills/ui-design-review/scripts/design-audit.mjs --file ./index.html --out audit-output
```

The script reports overflow, media dimensions, targets, focus indicators, accessible names, headings, viewport and language declarations, console errors and estimated contrast. Status 2 indicates high-severity results. Confirm heuristics manually; neither a clean result nor an accessibility tree establishes conformance.

### Step 4: Verify The Rendered Interface

1. Exercise the principal operation, invalid input, pending and error states, recovery, and navigation with authorised test data. Review console and network errors where applicable. Do not indiscriminately activate live controls with side effects.
2. Inspect layout, hierarchy and alignment under representative conditions. For a general web review, use 375, 768, 1024, 1440 and 1920 CSS px as an initial matrix; include supported extremes, zoom and stressed content. For a focused repair, select the affected conditions.
3. Traverse by keyboard, checking focus order, visibility, names, state and expected exit. Measure applicable contrast pairs. Exercise reduced motion and relevant platform accessibility settings. Use [Rendered Interface Verification](references/rendered-interface.md) for precise criteria and platform evidence. For native and mobile applications, complete the [native and mobile checklist](references/pro-rules.md).

## Reporting

Rank observations by severity and include the violated requirement, proposed correction and evidence. Use the actual viewport or device matrix in the report.

```
## Design Review — <page or URL>
**Verdict:** <deliverable / deliverable after fixes / requires revision>  ·  Viewports: 375/768/1024/1440/1920

### Blockers
- <observation> → <why it fails> → <the fix>  · evidence: <screenshot, console entry, measured value>

### High
### Medium
### Minor
### Sound Decisions
```

Rules:
- Distinguish current observations, source-only assessments and unverified checks. State when the runtime or tools were unavailable.
- Distinguish defects from preferences; only blockers and high findings justify withholding delivery.
- State when a recommendation comes from general guidance rather than a verified match for the product and platform.
- Never reproduce credentials, personal data, or private endpoints in findings or exported reports.
