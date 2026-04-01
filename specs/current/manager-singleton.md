### Specification: global `Manager` singleton (as implemented)

**Scope:** `Spindle/src/Spindle/SubsystemManagers/Manager.h`, `Manager.cpp`

---

### Role

A **global** (not in `Spindle` namespace) singleton accessed via **`Manager::get()`**. It is wrapped by **`ManagerSubsystem`** for ordered engine start-up/shut-down.

---

### Lifecycle

- **`startUp()`** — asserts not already initialised; sets `isInitialized = true`.
- **`shutDown()`** — asserts initialised; calls **`stopAllProcesses()`**; clears `isInitialized`.
- **Destructor** — asserts not initialised (expects clean shut-down).

---

### `stopAllProcesses()` (as implemented)

- Asserts initialised; **no registered processes** are defined in the current implementation — placeholder for future game-level ticking.

---

### Limitations (as implemented)

- No public API yet for registering per-frame game logic; see [docs/private/specs/game_manager/game-manager-spec.md](../game_manager/game-manager-spec.md) and [game_manager_architecture_decisions.md](../game_manager/game_manager_architecture_decisions.md).
