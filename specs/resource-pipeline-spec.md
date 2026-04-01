### Specification: resource pipeline (async loads, errors, archives)

**Status:** draft specification (not implementation-complete)  
**Related:** `Resources/ResourceManager.h`, `FileSystem/VirtualFileSystem.h`, `FileSystem/AsyncIo.h`, `FileSystem/ArchiveFileSource.h`  
**Strategic alignment:** [game_manager/spindle_next_gen_alignment.md](game_manager/spindle_next_gen_alignment.md) (streamed content, thin frame graph, observability).

---

### 1. Purpose

Extend the resource system from **synchronous load-on-acquire** toward a **pipeline** that supports asynchronous I/O, clear **failure** semantics, optional **archive / pack** sources, and streaming-friendly ticking—without breaking reference counting and loader contracts.

---

### 2. Goals

- **Async path:** resources may transition `Loading` → `Loaded` or `Failed` without blocking the main thread for disk I/O where possible.
- **Deterministic IDs:** canonical paths and `ResourceId` rules remain stable; async does not introduce duplicate loads for the same logical asset unless explicitly allowed.
- **Failure handling:** failed reads, missing files, and loader finalisation failures set **`Failed`** state, log at appropriate level, and do not leak intermediate memory.
- **Tick integration:** `ResourceManager::TickStreaming()` (or successor) drains completed I/O and advances loads on a defined thread contract (main thread unless otherwise specified).
- **Archives:** `ArchiveFileSource` (or equivalent) becomes a **real** `IFileSource` implementation with documented format or adapter plug-in behaviour.

### 3. Non-goals

- GPU upload as part of “streaming” (may remain in loader `OnLoaded` hooks).
- Networked asset delivery (CDN, HTTP) unless added later.
- Full content-addressable storage or database backend.

---

### 4. State machine (normative)

Reuse and clarify `ResourceState`:

| State | Meaning |
|-------|---------|
| `Unloaded` | No bytes committed; refcount may be zero. |
| `Loading` | I/O or decode in progress. |
| `Loaded` | Runtime object available; refcount governs lifetime. |
| `Failed` | Unrecoverable error for this acquire; release path must still be safe. |
| `Unloading` | Optional explicit unload in flight (if implemented). |

Rules:

- Transitions must be **monotonic** except controlled retry policies (if any—default: no silent retry).
- **Double acquire** while `Loading` must be defined (e.g. refcount only, single completion).

---

### 5. Async I/O integration

- **Submission:** read requests target **resolved paths** through the `VirtualFileSystem` where possible so mounts and overrides apply consistently.
- **Buffers:** ownership of read buffers until completion must be documented (e.g. pending queue owns buffer until finalise).
- **Thread safety:** if workers touch `ResourceManager`, specify locks or “main thread only” completion.

---

### 6. Archive / pack files

- **Mounting:** archives appear as `IFileSource` instances with priority in `VirtualFileSystem` (existing mount model).
- **Format:** spec should reference a concrete minimal format (e.g. directory table + blob store) or explicitly defer to a third-party library with a thin adapter.
- **Read-only:** default archive mount is read-only; write-back is out of scope unless specified.

---

### 7. Acceptance criteria

- [ ] Documented state machine matches implementation in `ResourceManager`.
- [ ] At least one **async** load path is test-covered (pending → loaded or failed).
- [ ] `TickStreaming` has defined behaviour when no pending work exists (no allocations storm).
- [ ] Archive source can serve `ReadAll` for at least one test asset pack (once format is chosen).
- [ ] `docs/public/fileSystemAndResources.md` updated to describe async and archives.

---

### 8. References

- Gregory, *Game Engine Architecture* (3rd ed.), resources and file system chapters.
- `docs/public/fileSystemAndResources.md`
