### Specification: tools and asset conditioning pipeline

**Status:** draft specification (not implementation-complete)  
**Related:** repository layout (`Spindle/` runtime vs future `Tools/`), `docs/public/architecture.md`

---

### 1. Purpose

Describe how **out-of-game tooling** integrates with Spindle: asset **conditioning** (import, bake, compress), **manifests** or **build graphs**, and **invocation** from build systems (MSBuild, command line, CI). The runtime remains in `Spindle/`; this spec defines the **contract** for a separate tools layer without mandating a particular language for tools.

---

### 2. Goals

- **Deterministic outputs:** given the same source assets and tool versions, conditioned outputs are reproducible (hash-stable where practical).
- **Manifest-driven:** a human-readable or machine-readable **manifest** lists inputs, outputs, and transform steps (even if v1 is a single JSON file).
- **CI-friendly:** tools exit with non-zero status on failure; logging is redirectable to files.
- **Runtime alignment:** output formats match what `IResourceLoader` and `VirtualFileSystem` expect (paths, endianness, version tags).

### 3. Non-goals

- Shipping a full **editor** (viewport, scene editing, undo stack).
- Live hot-reload in the runtime (may be a later spec).
- Cross-platform tool binaries on day one (Windows-first is acceptable if documented).

---

### 4. Repository layout (proposed)

| Area | Responsibility |
|------|----------------|
| `tools/` or `SpindleTools/` (TBD) | Command-line importers, conditioners, validators. |
| `content/` or `assets/` (TBD) | Source art (git-LFS as needed). |
| `build/assets/` (TBD) | Conditioned outputs consumed by the game at runtime or copied into deployment. |

Exact folder names are **TBD**; this spec requires that the chosen layout be documented in `README.md` once created.

---

### 5. Pipeline stages (conceptual)

1. **Validate** source files (schema, version, dependencies).
2. **Transform** (e.g. mesh optimisation, texture compression, shader permutation bake).
3. **Write** runtime blobs + sidecar metadata (hashes, dependency lists).
4. **Register** outputs in a **catalogue** the runtime can load (file list, pak index, or string-id map).

Stages may be collapsed into a single executable in early iterations if behaviour matches this logical model.

---

### 6. Integration points

- **Build:** MSBuild `PreBuildEvent` / custom target, or standalone script invoked from CI.
- **Runtime:** `ResourceManager` loads conditioned assets by path or id; **no** dependency on tool source paths at runtime.

---

### 7. Acceptance criteria

- [ ] Documented entry point (executable name + arguments) for “build all assets”.
- [ ] At least one **end-to-end** path: source asset → conditioned file → loaded by existing loader in a test or sample.
- [ ] Version field or magic header on conditioned files to detect mismatch with runtime.
- [ ] This spec linked from `README.md` or `docs/public/architecture.md`.

---

### 8. References

- Gregory, *Game Engine Architecture* (3rd ed.), tools of the trade and content pipelines.
- `docs/public/fileSystemAndResources.md`
