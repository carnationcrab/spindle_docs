### Specification: entry point, logging, and build modes (as implemented)

**Scope:** `Spindle/src/Spindle/EntryPoint.h`, `Spindle/src/Spindle/Log.h`, `Spindle/src/Spindle/Log.cpp`  
**Platform:** `SPINDLE_PLATFORM_WINDOWS` — `main` is compiled only when this is defined (see `EntryPoint.h`).

---

### Behaviour

1. **`Log::Init()`** runs first after process start.
2. **If `SPINDLE_TEST` is defined** (Test configuration):
   - `Initialiser::Init()` runs a minimal bootstrap (see `initialiser-and-test-bootstrap.md`).
   - `RUN_ALL_TESTS()` runs the registered test suite (`SpindleTest.h`).
3. **Otherwise (production)**:
   - `CreateApplication()` (client-provided) returns an `Application*`.
   - `app->Run()` runs the client application (typically constructs `EngineLoop` — see `application-and-client-entry.md`).

---

### Test compilation model

Test translation units are **included** by `EntryPoint.h` (`#include "Test/....cpp"`). Tests register via `TEST_CASE` macros that hook static initialisers into `SpindleTest::TestFramework`. This is deterministic and avoids a separate test runner binary, at the cost of longer compile times for the Sandbox executable.

---

### Logging

- **Implementation:** spdlog-backed loggers (`Log.h`).
- **Channels:** core, client, and test loggers; macros `SPINDLE_CORE_*`, `SPINDLE_*`, `SPINDLE_TEST_*`.

---

### Limitations (as implemented)

- No non-Windows entry point in `EntryPoint.h` (`#else` path not shown for other platforms).
