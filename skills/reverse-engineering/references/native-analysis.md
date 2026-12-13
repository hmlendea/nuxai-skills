# Native Analysis

For native binaries and firmware, establish the digest and leading bytes before interpretation. Inspect format headers, architecture, sections, imports, exports, symbols, relocations, strings, debug links, hardening metadata, and initialisers before disassembly. Select functions by stable addresses or symbols and preserve offsets in findings.

Use pseudocode and control-flow output as analytical aids, not source-code truth. Indirect calls, stripped symbols, packed regions, missing debug information, and unsupported instruction paths create unknowns. Do not execute an unknown target merely to resolve a static ambiguity; use an isolated, authorised runtime observation only when the question requires it.
