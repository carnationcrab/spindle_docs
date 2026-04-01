### Specification: runtime subsystems (render, audio, input, physics)

**Status:** draft specification (not implementation-complete)  
**Related:** `docs/public/subsystems.md`, `Subsystems/ISubsystem.h`, `Engine/EngineLoop.h`  
**Strategic alignment:** [game_manager/spindle_next_gen_alignment.md](game_manager/spindle_next_gen_alignment.md) (jobs, async services, subsystem ownership).

---

### 1. Purpose

Expose **rendering, audio, input, and physics** as first-class engine services with the same lifecycle rules as existing subsystems (`ISubsystem`, `EngineBootstrap`). Today the engine loop may reference these concerns only indirectly or via placeholders; this spec defines how they become **named, ordered, testable** components.

---

### 2. Goals

- Each major runtime concern has an **`ISubsystem` implementation** with a stable `Name()` and explicit `StartUp()` / `ShutDown()`.
- **Start-up order** is documented and enforced in one place (e.g. `EngineLoop` bootstrap list). Shut-down is the reverse order.
- **Null or stub backends** are valid: the interface and ordering must work before any real GPU/audio/physics SDK is integrated.
- **Failure semantics:** `StartUp()` may return `false`; `EngineBootstrap` unwinds already-started subsystems.

### 3. Non-goals (for this spec)

- Choosing a specific renderer (D3D12/Vulkan), audio API, or physics engine.
- Defining gameplay entity/component systems (that may sit *above* these subsystems).
- Editor or tooling UI (see `tools-and-asset-pipeline-spec.md`).

---

### 4. Proposed subsystems

| Subsystem | Responsibility (high level) |
|-----------|----------------------------|
| **Input** | Sample host devices; expose a frame-coherent input state to gameplay and UI. |
| **Physics** | Simulation step, collision detection, integration; consumes fixed timestep from the loop. |
| **Audio** | Voice management, mixing, streaming; optional busses and listener transforms. |
| **Render** | Frame submission: begin/end frame, scene submission, present; ties to swap chain when available. |

Exact class names and file layout are implementation details, but each must implement `ISubsystem` and remain **constructible without side effects** in its constructor.

---

### 5. Ordering constraints (informative)

Typical dependency order (subject to project decisions):

1. Low-level services already present (e.g. logging, file system, jobs).
2. **Input** (needed before gameplay/physics if sampling is polled at frame start).
3. **Physics** (may depend on jobs for parallel islands).
4. **Audio** (may depend on resource system for clips).
5. **Render** (often last among frame consumers; may depend on loaded resources and scene description).

The spec requires that **the chosen order be explicit in code and repeated in this document** when implementation lands.

---

### 6. Interfaces and data flow

- **Frame context:** subsystems consume `FrameContext` (or a dedicated per-domain context) from `EngineLoop` where appropriate; avoid hidden singletons for *per-frame* data.
- **Fixed vs variable timestep:** physics belongs on the **fixed** update path; input sampling is usually **once per frame** before variable updates unless otherwise documented.
- **Render:** must not block the entire engine on GPU work without an async story; document any GPU sync points.

---

### 7. Testing and diagnostics

- Each subsystem should log start-up and shut-down at core log level.
- Automated tests may use **stub** implementations that record call order without opening windows or devices where possible.

---

### 8. Acceptance criteria

- [ ] Four `ISubsystem` types exist (or documented aliases) for Input, Physics, Audio, Render.
- [ ] They are registered in a **single ordered list** with reverse-order shut-down.
- [ ] A failed `StartUp()` triggers unwind and leaves the engine in a safe state.
- [ ] Documentation in `docs/public/subsystems.md` is updated to list the new subsystems and order.

---

### 9. References

- Gregory, *Game Engine Architecture* (3rd ed.), subsystem and engine layer discussions.
- Existing: `docs/public/architecture.md` (boot and per-frame order).
