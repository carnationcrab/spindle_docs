### Specification: subsystem lifecycle (`ISubsystem`, `EngineBootstrap`, adapters) (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Subsystems/ISubsystem.h`  
- `Spindle/src/Spindle/Subsystems/EngineBootstrap.h`, `EngineBootstrap.cpp`  
- `Spindle/src/Spindle/Subsystems/ManagerSubsystem.h`  
- `Spindle/src/Spindle/Subsystems/JobSystemSubsystem.h`

---

### `ISubsystem`

- **Virtual interface:** `StartUp()` → `bool`, `ShutDown()` → `void`, `Name()` → `const char*`.
- **Rule (documented in code):** constructors/destructors must not perform engine work; all work in `StartUp` / `ShutDown`.

---

### `EngineBootstrap`

- **`Add(ISubsystem&)`** appends to an ordered list (pointers stored).
- **`StartUpAll()`** iterates in order; on first failure, unwinds already-started subsystems in **reverse** order and returns `false`.
- **`ShutDownAll()`** shuts down in **reverse** order if any subsystems had started successfully.

---

### Current adapters

| Adapter | Wraps |
|---------|--------|
| **`ManagerSubsystem`** | Global **`::Manager`** — `StartUp` / `ShutDown` delegate to `Manager::startUp` / `shutDown`. |
| **`JobSystemSubsystem`** | **`Spindle::JobSystem`** — holds worker count; `StartUp` calls `JobSystem::StartUp`, `ShutDown` calls `ShutDown`. |

---

### Where registered

- **`EngineLoop::StartUpAllSubsystems()`** adds, in order: `ManagerSubsystem`, `JobSystemSubsystem`.
- **`Initialiser::Init()`** adds only `ManagerSubsystem` (test bootstrap).

---

### Limitations (as implemented)

- No render/audio/input/physics subsystems in the bootstrap list yet (see planned specs under `docs/public/specs/`).
