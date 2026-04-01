### Specification: core macros, settings, and DLL ABI (as implemented)

**Scope:** `Spindle/src/Spindle/Core.h`, `Spindle/src/Spindle/SETTINGS.h`

---

### `Core.h`

- Defines **`SPINDLE_API`** for Windows DLL export/import:
  - When building the Spindle DLL: `SPINDLE_BUILD_DLL` → `__declspec(dllexport)` on exported types.
  - When consuming from an executable: `dllimport`.
- **Non-Windows:** currently `#error` — Windows-only at this layer.

---

### `SETTINGS.h`

- Global numeric and type aliases used across the engine (e.g. epsilon constants for tests and math).
- Intended as a single include for shared tuning; not a runtime config file (see `configuration-database.md` for file-backed config).

---

### Usage

Types and functions meant to cross the DLL boundary should be marked **`SPINDLE_API`** where the implementation requires export (MSVC-specific; may produce C4251 warnings for STL members in exported classes).
