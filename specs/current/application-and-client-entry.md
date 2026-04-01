### Specification: application and client entry (as implemented)

**Scope:** `Spindle/src/Spindle/Application.h`, `Spindle/src/Spindle/Application.cpp`  
**Client:** `Sandbox/src/Sandbox.cpp` (example host).

---

### `Application`

- **Constructor / destructor:** empty in the base implementation.
- **`Run()`:** constructs `EngineLoop`, calls `loop.Run()`, then returns when the loop exits.

---

### Client contract

- **`Spindle::Application* Spindle::CreateApplication()`** must be defined in the client executable (e.g. Sandbox). It returns a heap-allocated `Application` (or subclass). The entry point **deletes** the instance after `Run()` returns.

---

### Dependencies

- Pulls in `Engine/EngineLoop.h` via `Application.cpp`.

---

### Limitations (as implemented)

- Sandbox implementation is minimal: no game-specific systems registered on `UpdateScheduler` unless added later in the client.
