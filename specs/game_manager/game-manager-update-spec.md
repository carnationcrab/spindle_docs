### Specification: game manager — implementation and update story

**Status:** implementation roadmap (not done in code)  
**Depends on:** [game-manager-spec.md](game-manager-spec.md), [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md), [decision_factors.md](decision_factors.md#decided-outcomes-spindle), [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md)

---

### 1. Purpose

Track **engineering work** to realise the **game manager** as documented: gameplay registers through **`Manager`** into **`UpdateScheduler`**; **`stopAllProcesses()`** clears gameplay work before subsystem shut-down; behaviour stays inside **`EngineLoop::RunOneFrame`** (single update authority).

This document is the **story / sprint-facing** spec. Design intent remains in **game-manager-spec**; policy remains in **game_manager_architecture_decisions** and **decision_factors**. **Next-generation** constraints (streaming proc-gen, async AI dialogue, math-heavy jobs) are documented in **spindle_next_gen_alignment**; this story implements **only** the **`Manager`** façade and loop wiring—**not** full AI or proc-gen subsystems.

---

### 2. Scope

**In scope**

- Wiring **`Manager`** to the **`UpdateScheduler`** owned by **`EngineLoop`**.
- Public registration API on **`Manager`** for **gameplay** (variable / fixed / rare), matching **`FrameContext`** and existing scheduler semantics.
- **`stopAllProcesses()`** implementation consistent with **`shutDown()`**.
- Documentation updates for **as-implemented** behaviour (`manager-singleton`, [architecture.md](../../../public/architecture.md), tests as appropriate).

**Out of scope** (unless pulled into a later revision of this spec)

- ECS, scene graph, scripting, save games (see **game-manager-spec** non-goals).
- Changing **`UpdateScheduler`** phase order inside **`RunOneFrame`** except to add an **optional** documented **`Manager::tick`** call if explicitly chosen.
- Runtime feature flags that let gameplay bypass **`Manager`** in shipping builds.

---

### 3. Preconditions (already decided)

- Single update authority: **`EngineLoop::RunOneFrame`** only.
- Two registration surfaces: gameplay → **`Manager`**; engine → **`EngineLoop::Scheduler()`**; duplicate-tick rule per logical system.
- **`ManagerSubsystem`** remains the **`ISubsystem`** adapter for **`::Manager`** start-up/shut-down order.

---

### 4. Mechanical decisions to lock before or in Story 1

These are the **open implementation items** from [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) § Open decisions, collapsed into choices for the first coding pass:

| Decision | Options | Notes |
|----------|---------|--------|
| **Scheduler access** | **`Manager::startUp`** gains a pointer/reference to **`UpdateScheduler`**, supplied by **`EngineLoop`** when subsystems start; or **`Manager`** receives it via a **single** `bindScheduler` call from **`EngineLoop`** immediately before **`StartUpAll`** | Must not create a second scheduler; must be **main-thread** and **once** per run. |
| **Façade mechanics** | **Thunk** (one **`RegisterVariable`/`Fixed`/`Rare`** on **`UpdateScheduler`** that dispatches **`Manager`** internal lists) vs **per-callback** registration (requires **unregister** or equivalent on **`UpdateScheduler`**) | Record the choice in code comments and in **manager-singleton** spec. |
| **Optional `Manager::tick`** | Implement a **no-op** or **omit** until orchestration needs it; if added, insert **after** fixed-step loop, **before** render stub in **`RunOneFrame`** | Aligns with **game-manager-spec** §6 and **architecture** §4.2. |

Lock these in the **first PR** that touches **`Manager`** wiring, or in a short **spike** note linked from this file.

---

### 5. Story breakdown (suggested order)

#### Story A — Design spike (documentation + prototype branch optional)

- [ ] Record chosen options from §4 in this file or in **`Manager`** header comment.
- [ ] Sketch call sequence: **`EngineLoop::StartUpAllSubsystems`** → **`ManagerSubsystem::StartUp`** → **`Manager::startUp(...)`** with scheduler access.

**Done when:** reviewers agree on thunk vs per-callback and how **`UpdateScheduler`** is passed.

---

#### Story B — `Manager` registration API (gameplay façade)

- [ ] Add **`Manager`** API for registering/unregistering **gameplay** callbacks (variable, fixed, rare) consistent with **`UpdateScheduler`** signatures.
- [ ] Implement façade using §4 choice (internal lists + thunks **or** forward to **`UpdateScheduler`** with unregister support).
- [ ] **`stopAllProcesses()`** clears all gameplay registrations and is safe if called twice.
- [ ] **`startUp`/`shutDown`** remain the lifecycle pair; **`shutDown`** calls **`stopAllProcesses()`** before clearing state (existing order preserved).

**Done when:** a unit test or minimal **`Sandbox`** path registers a no-op gameplay callback and sees it run inside **`RunOneFrame`** without duplicate ticks.

---

#### Story C — `EngineLoop` integration

- [ ] **`EngineLoop`** supplies **`UpdateScheduler`** to **`Manager`** at the correct time (before **`UpdateScheduler`** ticks run; after **`Manager::startUp`** in bootstrap order).
- [ ] Profiler scope for gameplay façade optional (e.g. **`Manager`/`Gameplay`** under **`UpdateScheduler`** scopes).
- [ ] [docs/public/architecture.md](../../../public/architecture.md) §4.2 updated if **`Manager::tick`** or façade timing changes visible order.

**Done when:** production **`Application::Run`** path exercises **`Manager`** wiring; **`Initialiser`** test path behaviour documented if unchanged.

---

#### Story D — Documentation and acceptance

- [ ] [docs/private/specs/current/manager-singleton.md](../current/manager-singleton.md) reflects real API.
- [ ] **game-manager-spec** §6 acceptance checkboxes updated or superseded by this spec’s **§6** below.
- [ ] No contradiction with **Decided outcomes** in [decision_factors.md](decision_factors.md).

---

### 6. Acceptance criteria (implementation)

- [ ] Gameplay can register at least **variable-rate** work through **`Manager`** only; engine code may continue to use **`Scheduler()`** directly without violating duplicate-tick policy.
- [ ] **`stopAllProcesses()`** removes or disables gameplay callbacks so no gameplay runs after shut-down begins.
- [ ] **`EngineLoop`** remains the **only** frame graph; all new behaviour is invoked from **`RunOneFrame`** or from **`ISubsystem`** lifecycle—not ad-hoc threads.
- [ ] Mechanical choices in §4 are **recorded** in repository (this file or code).
- [ ] Automated test or documented manual test proves one registration pathway per test “logical system.”

---

### 7. References

- [game-manager-spec.md](game-manager-spec.md)
- [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md)
- `Spindle/src/Spindle/SubsystemManagers/Manager.*`
- `Spindle/src/Spindle/Subsystems/ManagerSubsystem.h`
- `Spindle/src/Spindle/Engine/EngineLoop.*`, `UpdateScheduler.*`
