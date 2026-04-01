### Specification: initialiser and test-mode bootstrap (as implemented)

**Scope:** `Spindle/src/Spindle/Initialiser.h`, `Spindle/src/Spindle/Initialiser.cpp`

---

### Purpose

Used only when **`SPINDLE_TEST`** is defined. Performs a **short** subsystem bootstrap to exercise `EngineBootstrap` + `ManagerSubsystem` without running the full `EngineLoop`.

---

### Behaviour

1. Constructs **`EngineBootstrap`**.
2. Adds **`ManagerSubsystem`** only (ordered list).
3. Calls **`StartUpAll()`** — on failure, logs fatal and unwinds.
4. On success, immediately calls **`ShutDownAll()`** (no engine loop; comment in source notes future extension).

---

### Relationship to production

Production path uses **`Application::Run()`** → **`EngineLoop`**, which includes a **different** subsystem list (manager + job system). See `subsystem-lifecycle.md` and `engine-loop-and-frame-context.md`.
