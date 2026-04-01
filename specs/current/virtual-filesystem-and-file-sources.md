### Specification: virtual file system and file sources (as implemented)

**Scope:**  
- `Spindle/src/Spindle/FileSystem/IFileSource.h`  
- `Spindle/src/Spindle/FileSystem/VirtualFileSystem.h`, `VirtualFileSystem.cpp`  
- `Spindle/src/Spindle/FileSystem/LooseFileSource.h`, `LooseFileSource.cpp`  
- `Spindle/src/Spindle/FileSystem/ArchiveFileSource.h`

---

### `IFileSource`

Interface: **`Exists`**, **`Open`**, **`ReadAll`**, **`List`** — all **`const`** on the source object.

---

### `VirtualFileSystem`

- **`Mount(IFileSource&, priority)`** — stores mount points and **sorts descending by priority** (simple bubble pass).
- **`pickSource(path)`** — returns first mount whose **`Exists(path)`** is true; if none, **falls back to first mount** (may be null).
- **`Exists` / `Open` / `ReadAll`** delegate to picked source.
- **`List`** — **only the highest-priority mount’s** `List` (merged listing noted as future work in source comment).
- **Async:** owns **`AsyncIoDispatcher`**; **`SubmitRead`** forwards to **`async.SubmitRead`** (comment: async paths currently assume **real OS paths**; archives would extend this).

---

### `LooseFileSource`

- Resolves paths under a **root** `Path`; implements **`IFileSource`** via **`FileSystem`** and **`Directory`**.

---

### `ArchiveFileSource`

- **Stub:** returns false/empty for all operations; holds **`Path archive`** for future pak/zip-style support. Comment in header documents intent.

---

### Dependencies

- `VirtualFileSystem.h` includes **`AsyncIo.h`** for **`IoRequest` / `IoRequestId`**.
