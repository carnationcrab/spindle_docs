### Specification: strings, views, identifiers, and UTF-8 helpers (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Strings/String.h`  
- `Spindle/src/Spindle/Strings/StringView.h`  
- `Spindle/src/Spindle/Strings/StringId.h`  
- `Spindle/src/Spindle/Strings/FixedString.h`  
- `Spindle/src/Spindle/Strings/Utf8.h`

---

### `String`

- Owns **`std::string`**; exposes **`view()`**, **`c_str`**, **`std()`**, **`sizeBytes`**, **`sizeCodePoints`** (via UTF-8 scan in **`StringView`**).

---

### `StringView`

- Thin wrapper over **`std::string_view`** with **`sizeCodePoints()`** for UTF-8 code point counting.

---

### `StringId`

- Opaque id type backed by a **64-bit** hash; used as **`ResourceId`**.
- Construction from UTF-8 strings; **`Raw()`**, equality, **`FromUtf8`**.

---

### `FixedString`

- Fixed-capacity string type (see header for template parameters and behaviour).

---

### `Utf8.h`

- Windows-specific conversion helpers behind **`SPINDLE_PLATFORM_WINDOWS`** (e.g. wide ↔ UTF-8); see header for exact functions.

---

### Usage

- **`Path`** stores **`String`**; resource paths are canonicalised for stable **`StringId`** hashes.
