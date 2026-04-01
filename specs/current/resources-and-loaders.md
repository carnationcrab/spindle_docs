### Specification: resources, handles, and loaders (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Resources/ResourceTypes.h`  
- `Spindle/src/Spindle/Strings/StringId.h` ( **`ResourceId`** alias )  
- `Spindle/src/Spindle/Resources/ResourceHandle.h`  
- `Spindle/src/Spindle/Resources/IResourceLoader.h`  
- `Spindle/src/Spindle/Resources/ResourceManager.h`, `ResourceManager.cpp`  
- `Spindle/src/Spindle/Resources/Loaders/BinaryBlobLoader.h`

---

### Identity and state

- **`ResourceId`** = **`StringId`** — hash of canonical UTF-8 path string.
- **`ResourceState`**: **`Unloaded`**, **`Loading`**, **`Loaded`**, **`Unloading`**, **`Failed`**.
- **`ResourceType`** enum includes **`Unknown`**, **`BinaryBlob`**, **`Text`**.

---

### `IResourceLoader`

Pipeline: **`LoadRaw(Blob)`** → **`ResolveDependencies(intermediate, ResourceManager&)`** → **`Finalise(intermediate)`** → **`OnLoaded`**, **`OnUnload`**.

---

### `ResourceHandle`

- **`Get()`** resolves the live pointer from **`ResourceManager::GetLoadedPointer`** — **`nullptr`** unless state is **`Loaded`** (safe across **`Loading` → `Loaded`**).
- **`State()`** queries **`ResourceManager::GetResourceState`**.
- **`IsReady()`** is **`State() == Loaded`**.
- **`operator*`** / **`operator->`** use **`Get()`** — undefined if not loaded (same as raw pointer).

---

### `ResourceManager`

- Constructed with a **`VirtualFileSystem&`** (reference; not owned).
- **`RegisterLoader`** inserts **`IResourceLoader*`** by **`Type()`**.

**Acquisition (same pipeline, two façades — see `docs/public/specs/resource-acquisition-blocking-and-async-spec.md`):**

| API | Behaviour |
|-----|-----------|
| **`AcquireAsync<T>(path, type)`** | Increments refcount; on **0→1** starts load. **Returns immediately** — state may be **`Loading`** until **`TickStreaming`** completes I/O and finalisation. **May hitch** only if you spin-wait; normal use pumps **`TickStreaming`** each frame. |
| **`AcquireBlocking<T>(path, type)`** | Same refcount/load start, then **waits** until **`Loaded`** or **`Failed`** (may block the calling thread for unbounded time). |
| **`Acquire<T>(path, type)`** | Alias for **`AcquireBlocking`**. |

- **`Release`** decrements refcount; at **0** calls **`unload`** (cancels pending async read if **`Loading`**).
- **`IsLoaded(handle)`** — true iff state **`Loaded`**.
- **`GetLoadedPointer(id)`** / **`GetResourceState(id)`** — query helpers for handles.
- **`TickStreaming()`** — drains completed async reads and runs loader finalisation on the calling thread.

---

### `BinaryBlobLoader`

- Header-only loader: **`LoadRaw`** allocates a **`Blob`** copy; **`Finalise`** returns that blob as runtime object; **`OnUnload`** deletes **`Blob`**.

---

### Limitations (as implemented)

- **`AcquireAsync`** completion is still **driven** by **`TickStreaming`** (and **`AcquireBlocking`** pumps it internally while waiting). No separate priority or frame budget yet.
- No dependency graph beyond **`ResolveDependencies`** hook.
- Archive / pack **`IFileSource`** async path not fully realised until **`ArchiveFileSource`** resolves OS paths.
