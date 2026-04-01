### Specification: configuration database (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Config/ConfigTypes.h`  
- `Spindle/src/Spindle/Config/ConfigDatabase.h`, `ConfigDatabase.cpp`

---

### Purpose

Key/value configuration with typed getters: **bool**, **int**, **float**, **string** — loaded from simple text files and/or command-line arguments.

---

### `ConfigDatabase` (behaviour)

- **`ApplyCommandLine(argc, argv)`** — parses flags such as **`--key`**, **`--no-key`**, **`--key=value`** (see implementation and tests in **`Test/ConfigTests.cpp`**).
- **`LoadFromTextFile` / `SaveToTextFile`** — persistence format (see **`ConfigDatabase.cpp`**).
- **`GetBool` / `GetInt` / `GetFloat` / `GetString`** — return defaults when key missing.

---

### Storage

- Internal map of string keys to **`ConfigEntry`** (see **`ConfigTypes.h`**).

---

### Limitations (as implemented)

- Not automatically wired into **`EngineLoop`** or **`SETTINGS.h`**; clients must load and query explicitly.
