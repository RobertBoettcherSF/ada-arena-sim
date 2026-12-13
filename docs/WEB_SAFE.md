# Web-safe Ada subset

Checked for the cull core (`src/arena*.ad*`). The native smoke may use `Text_IO`.

- [x] No tasking
- [x] No heap, allocators, or unbounded containers
- [x] No exception handlers (last-chance handler is the wasm runtime contract)
- [x] No `Text_IO` in the core
- [x] Fixed-size arrays and records only
- [x] No access types
- [x] Contracts and ranged subtypes on quantities
- [x] Rules take the world and the RNG state; the host shim holds one world
- [x] Integer arithmetic only, so native and wasm hashes match
- [x] English identifiers
