# Artefact Routes

Select the least invasive route that can answer the question.

| Target | Initial route | Follow-up |
|---|---|---|
| Archive or package | Inventory metadata and members | Extract selected members only |
| Android package | Inspect manifest, resources, classes, and references | Trace selected methods |
| Electron or JavaScript | Analyse the bundle/module graph | Trace the selected feature |
| Firmware | Map containers and metadata | Extract selected regions |
| Managed assembly | Inspect metadata, resources, and methods | Recover selected feature paths |
| Native binary | Inspect headers, imports, symbols, and strings | Disassemble selected functions |
| Recorded capture | Inspect the recording and producer metadata | Page selected records |
| Web application | Passive capture of the declared origin | Add declared API origins and actions only as authorised |

A route can establish declarations without establishing runtime behaviour. Preserve that distinction in the result.
