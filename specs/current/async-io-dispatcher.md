### Specification: asynchronous I/O dispatcher (as implemented)

**Scope:** `Spindle/src/Spindle/FileSystem/AsyncIo.h`, `AsyncIo.cpp`

---

### Model

- **Single worker thread** owns a queue of **`IoRequestId`** values; **`SubmitRead`** enqueues work.
- **`IoRequest`** carries **`String path`**, **`offset`**, **`size`**, **`dst`** buffer pointer.
- **`Poll` / `Wait` / `Cancel`** operate on **`HashMap<IoRequestId, Record>`** (status in **`std::atomic<IoStatus>`**).

---

### Worker behaviour

- Opens path via **`FileSystem::Open`**, **`Seek`**, **`Read`** into **`dst`**, compares bytes read to **`size`** → **`Complete`** or **`Failed`**.
- Respects **`Cancelled`** before and after read.

---

### Virtual file system

- **`VirtualFileSystem`** embeds **`AsyncIoDispatcher async`** and forwards **`SubmitRead`**, **`Poll`**, **`Wait`**, **`Cancel`** (see `virtual-filesystem-and-file-sources.md`).

---

### Limitations (as implemented)

- **`dst`** must remain valid until the request completes.
- No write-async or directory I/O.
