### Specification: game manager and world orchestration

**Status:** draft specification (not implementation-complete)  
**Related:** `SubsystemManagers/Manager.h`, `Subsystems/ManagerSubsystem.h`, `Engine/EngineLoop.cpp`  
**Implementation story:** [game-manager-update-spec.md](game-manager-update-spec.md)  
**Next-gen alignment:** [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md) (streaming proc-gen, async AI, math-heavy vs frame authority)  
**Engine principles:** [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) (non-negotiables and open decisions) · **Decided outcomes summary:** [decision_factors.md](decision_factors.md#decided-outcomes-spindle)

---

### 0. Non-negotiables (engine-wide)

The following apply to Spindle regardless of how **`Manager`** evolves. They align with *Game Engine Architecture* (3rd ed.) and scalable engine practice:

1. **Subsystem lifecycle** — `ISubsystem`, explicit `EngineBootstrap` order, reverse shut-down, no heavy work in constructors/destructors. See `docs/public/subsystems.md`.
2. **Single update authority** — **`EngineLoop::RunOneFrame`** is the **only** authoritative per-frame graph; no parallel game loops or alternate schedulers for the same class of work. **Decided;** see [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) §2.
3. **Explicit resource and update contracts** — VFS / `ResourceManager` and per-frame updates tie to documented APIs and `FrameContext` timing; no silent duplicate ticking.
4. **Deliberate parallelism** — jobs and threads integrate at known points; default main-thread gameplay unless stated otherwise.
5. **Observability** — logging and frame profiling as baselines; extend debug tooling from there.

**Registration policy (summary):** gameplay is expected to use **`Manager`** (facade into **`UpdateScheduler`**); engine code may use **`EngineLoop::Scheduler()`** directly. Both feed **one** scheduler and **one** loop—see **Decided policy: registration surfaces** in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md).

### 0.1 Decided registration policy (March 2026)

| | |
|--|--|
| **Authority** | **`EngineLoop::RunOneFrame`** only (see §0, item 2). |
| **Gameplay** | Register via **`Manager`** once the façade exists; do not use **`Scheduler()`** for the same logical system without a reviewed exception. |
| **Engine** | May register on **`EngineLoop::Scheduler()`** for non–game-rule hooks (streaming, render prep, diagnostics, etc.). |
| **Duplicate ticks** | Forbidden: one pathway per logical system. |
| **Shipping toggles** | No runtime flags that bypass **`Manager`** for gameplay or weaken ordering guarantees. |

**Rule of thumb:** player-facing simulation, modes, game rules → **`Manager`**. Engine service integration → **`Scheduler()`**, with a comment naming the phase.

Full narrative: [decision_factors.md § Decided outcomes](decision_factors.md#decided-outcomes-spindle). Full text and code pointers: [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md).

### 0.2 Next-generation product constraints (strategic)

Spindle aims at **streamed procedural generation**, **generative AI** for NPC dialogue, and **math-heavy** processes. Those features must **respect** §0 (single update authority, explicit contracts, deliberate parallelism, observability). Heavy or high-latency work belongs in **jobs**, **streaming pipelines**, and **async services** with **clear ownership**—see [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md) and § **Spindle product direction** in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md).

---

### 1. Purpose

Elevate the global **`Manager`** (and its subsystem adapter) from a **placeholder singleton** into a **documented orchestration layer** for gameplay-level systems: registration, per-frame ticking, ordered shutdown, and clear boundaries versus **engine subsystems** (`ISubsystem`) and **update scheduling** (`UpdateScheduler`).

---

### 2. Goals

- **Explicit registration:** gameplay or high-level services can register **tick callbacks** or interfaces with deterministic order.
- **Lifecycle alignment:** `startUp` / `shutDown` on `Manager` pairs with `ManagerSubsystem` and does not fight `EngineBootstrap` ordering.
- **Time basis:** ticks receive **game time** or **real time** according to a documented contract (match `FrameContext` fields).
- **No duplicate hierarchy:** clarify whether scene graphs, entities, or scripts live *under* the manager or in parallel modules.

### 3. Non-goals

- Full **ECS** definition (entities, archetypes, queries)—may be layered later.
- Serialisation and save games.
- Multiplayer replication.

---

### 4. Relationship to other systems

**Single update authority:** all per-frame update **order** is defined by **`EngineLoop::RunOneFrame`**. **`Manager`** and **`UpdateScheduler`** are **not** competing authorities—they are mechanisms **within** that graph.

| System | Relationship |
|--------|----------------|
| `EngineLoop` | Owns the frame graph; invokes **`UpdateScheduler`** ticks (and optional **`Manager::tick`** when specified). |
| `Manager` | **Gameplay-facing** registration façade into **`UpdateScheduler`** (once implemented). Game code should **not** register gameplay systems directly on **`Scheduler()`** without an agreed exception. |
| `UpdateScheduler` | **Single** concrete scheduler for variable / fixed / rare phases; fed by **`Manager`** (gameplay) and by **direct** registration for **engine-facing** hooks. **Duplicate-tick rule:** one pathway per logical system—see [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md). |
| `ISubsystem` | Engine services (render, audio, …); **not** gameplay scripts. Distinct from per-frame callbacks; lifecycle via bootstrap. |

---

### 5. Proposed responsibilities

- Maintain a **list of game processes** (function pointers, vtables, or handles—implementation choice). **Default ordering:** **insertion order** within each phase (variable / fixed / rare), consistent with *Game Engine Architecture* (3rd ed., §16.6.3): prefer **explicit phases** and **dependency-aware buckets** over arbitrary per-callback **priority**; if priority is ever added, document **tie-breaking** and determinism—see [decision_factors.md](decision_factors.md#strict-insertion-order-vs-priority).
- **`stopAllProcesses()`** clears or gracefully stops processes before subsystem shut-down where required.
- **Threading:** default single-threaded; any jobified game systems must opt in explicitly.

---

### 6. Acceptance criteria

Design-level criteria below; **implementation** checkboxes and story order live in [game-manager-update-spec.md](game-manager-update-spec.md).

- [ ] Public API for registering and unregistering tickable processes is documented.
- [ ] `EngineLoop` documents **when** `Manager::tick` runs relative to `UpdateScheduler` ticks (if implemented).
- [ ] Shut-down order: game processes stop before engine subsystems that they might reference (or references are nulled safely).
- [ ] `docs/public/architecture.md` contains a short subsection linking to this spec (see §4.4 and registration notes).

---

### 7. References

- Gregory, *Game Engine Architecture* (3rd ed.) — Ch 6 (engine support systems), Ch 8 (game loop), **Ch 16 §16.6.3–§16.6.3.2** (phased and bucketed game object updates). Local: `docs/private/game-engine-architecture-3rd.pdf`.
- `docs/public/subsystems.md`
- [decision_factors.md](decision_factors.md) — insertion order vs priority, GEA alignment.
