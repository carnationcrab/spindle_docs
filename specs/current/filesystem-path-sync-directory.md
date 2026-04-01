### Specification: path, synchronous file system, directory scan (as implemented)

**Scope:**  
- `Spindle/src/Spindle/FileSystem/Path.h`, `Path.cpp`  
- `Spindle/src/Spindle/FileSystem/FileSystem.h`, `FileSystem.cpp`  
- `Spindle/src/Spindle/FileSystem/Directory.h`, `Directory.cpp`

---

### `Path`

- Wraps **`String`**; supports **`Canonicalise()`**, splitting (**`Directory` / `Filename` / `Extension`**), **`Join`**, absolute/relative helpers (see header).
- **`SPINDLE_API`** — implementation in `.cpp`.

---

### `FileSystem` (static API)

- **`Open` / `Close` / `Read` / `Write` / `Seek` / `Tell`** — `stdio`-backed file handles.
- **`Stat`** — `std::filesystem` metadata (exists, directory, size, best-effort modified time).
- **`ReadAll`** — reads entire file into **`Blob`** (chunked read into **`DynamicArray<uint8_t>`**).
- **`WriteAll`** — writes a byte range to path.

**Platform:** `_fseeki64` / `_ftelli64` on Windows for large files.

---

### `Directory`

- **`ListDirectory(StringView dir, bool recursive)`** — returns **`DynamicArray<DirectoryEntry>`** with **`Path`**, **`isDirectory`**, **`FileStats`** via **`std::filesystem::directory_iterator`** or **`recursive_directory_iterator`**.
- Missing or inaccessible paths yield **empty** output.

---

### Conventions

- Canonical paths are used for stable resource ids and hashing elsewhere (see `resources-and-loaders.md`).
