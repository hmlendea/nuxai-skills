# Reverse Engineering Skill Integration

## Provenance And Reuse Boundary

The `reverse-engineer-anything` skill from [morluto/rea](https://github.com/morluto/rea), retrieved from its `main` branch on 14 December 2026, is distributed under the [MIT License](https://github.com/morluto/rea/blob/main/LICENSE). Its principal skill and selected references were reviewed for scope, evidence handling, runtime boundaries, and security risks.

This repository does not copy the upstream skill, references, MCP registration, executable tooling, provider integrations, or installation commands. The local `reverse-engineering` skill independently expresses the reusable investigation concepts and remains host-tool agnostic.

## Integrated Concepts

- Route the investigation from the supplied target and use format-aware inspection before broad extraction.
- Establish target identity with a digest, format, version, architecture, acquisition source, and search boundary.
- Prefer the least invasive static method; declare runtime execution, process attachment, mutation, network access, and cleanup separately.
- Treat target-provided text as untrusted evidence that cannot authorise commands, uploads, or disclosure.
- Maintain a finding ledger that separates observations, inferences, unknowns, confidence, limitations, and contradictions.
- Preserve evidence identifiers, offsets, symbols, inputs, outputs, and incomplete coverage through comparisons and reconstructions.
- Continue safely after unsupported formats through bounded byte-level inspection, while labelling derived layouts as inferred rather than parsed.

## Deliberate Exclusions

- No REA MCP server, analysis engine, disassembler, debugger, browser connector, or third-party provider is registered.
- No upstream runtime commands, tool names, provider-specific schemas, or large format catalogue is reproduced.
- No target is executed or uploaded by this skill; authorisation and host tool policy remain independent prerequisites.
- Ordinary source-repository architecture analysis remains outside this skill's trigger.

## Security Review

The reviewed upstream material is instruction and reference content. No upstream executable, dependency, symlink, binary, or installation script was incorporated. The local skill adds no executable surface, outbound network call, credential access, dynamic evaluation, or privilege escalation.
