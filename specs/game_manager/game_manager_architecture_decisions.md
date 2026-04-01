# Game manager — architecture notes

Spindle engine-wide principles that apply **before** gameplay-specific choices (e.g. ECS layout, data-driven content). Those topics are **out of scope** for this file until explicitly specified elsewhere.

---

## Non-negotiables (GEA-aligned)

These anchor Spindle to *Game Engine Architecture* (3rd ed., Gregory) and to maintainable, production-scale engine development. They are **not** optional style preferences.

### 1. Subsystem lifecycle

- Engine services that participate in process start-up implement **`ISubsystem`** with **`StartUp()`** / **`ShutDown()`**; constructors and destructors do **no** real work.
- Ordering is **explicit** via **`EngineBootstrap`**; shut-down is **reverse** order; failed **`StartUp()`** unwinds already-started subsystems.
- **Reference:** [docs/public/subsystems.md](../../../public/subsystems.md), `Spindle/src/Spindle/Subsystems/EngineBootstrap.*`

### 2. Single update authority (one loop owner)

**Status: decided.** Spindle commits to **one** per-frame execution graph owned by **`EngineLoop`**.

- **`EngineLoop::RunOneFrame`** (and the production **`Run`** path) is the **only** place that defines **order** for a frame: platform pump, clocks, **`FrameContext`**, allocator reset, **`UpdateScheduler`** phases, fixed step, render hook, resource streaming tick, profiling boundaries.
- There must be **no** second “game loop,” **no** alternate scheduler that runs the same class of simulation work, and **no** hidden periodic updates outside this graph (custom threads polling gameplay, duplicate fixed-step drivers, etc.).
- **Registration** (who hooks **`UpdateScheduler`**, optional **`Manager::tick`**) is **subordinate** to this authority: callbacks run **because** the loop invokes them at defined points—not because other code invents its own frame cadence.
- New phases (e.g. optional **`Manager::tick`**) must be **named in that graph** in [architecture.md](../../../public/architecture.md) and in code, not introduced as parallel loops.
- **Reference:** `Spindle/src/Spindle/Engine/EngineLoop.cpp`, [docs/public/architecture.md](../../../public/architecture.md) §4.2

### 3. Explicit resource and update contracts

- **Resources:** loading, lifetime, and async completion paths must stay **documented** and **consistent** with the VFS and **`ResourceManager`** APIs (who may call **`Acquire`**, what **`TickStreaming`** drains, etc.).
- **Updates:** anything that runs simulation or gameplay work per frame must tie to **documented** scheduler phases and **`FrameContext`** timing (**real** vs **game** time, **`fixedDt`**, **`interpolationAlpha`**). No duplicate registration of the same logical system without an explicit rule.
- **Ordering (GEA §16.6.3–§16.6.3.2):** *Game Engine Architecture* favours **phased** updates and **dependency buckets** over arbitrary numeric **priority** for generic callbacks. Spindle’s **`UpdateScheduler`** uses **variable / fixed / rare** as coarse phases and **insertion order** within each list by default; see [decision_factors.md](decision_factors.md#strict-insertion-order-vs-priority).
- **References:** `Spindle/src/Spindle/Resources/ResourceManager.*`, `Spindle/src/Spindle/Engine/UpdateScheduler.*`, `Spindle/src/Spindle/Engine/FrameContext.h`

### 4. Deliberate parallelism

- **Job system** exists for background work; integration with the frame (**when** work is kicked, **when** results are consumed, **what** may run during **`Wait`**) must be **conscious**, not ad-hoc threading in gameplay.
- Default assumption: gameplay registration and scheduled callbacks run on the **main thread** unless a subsystem documents otherwise.
- **Reference:** `Spindle/src/Spindle/Jobs/JobSystem.*`, `FrameContext::jobs`

### 5. Observability

- **Logging** uses the established Spindle logging macros; transitions worth debugging (bootstrap, subsystems) remain **loggable**.
- **Frame profiling** scopes frame boundaries and major phases so regressions are visible in data.
- Room to grow toward book-style debug draw, console, memory stats—without replacing the above baseline.
- **References:** `Spindle/src/Spindle/Profiling/FrameProfiler.*`, entry-point logging docs as applicable

---

## Decided policy: registration surfaces vs update authority

**Single update authority** (above) does **not** require a single C++ registration API. Spindle allows **two registration pathways** that both feed the **same** **`UpdateScheduler`** inside **`EngineLoop`**—that is still **one** authority, **one** frame graph.

| Pathway | Intended callers | Mechanism |
|--------|------------------|-----------|
| **Gameplay-facing** | Game code, modes, high-level game systems | Register via **`Manager`** (facade into **`UpdateScheduler`** once implemented). |
| **Engine-facing** | Engine subsystems, render prep hooks, low-level drivers that are not “game rules” | Register directly on **`EngineLoop::Scheduler()`** (or subsystem-owned wrappers), as today. |

**Normative rule:** each **logical system** (one coherent unit of simulation or service) uses **exactly one** pathway—**no** registering the same work both through **`Manager`** and through direct **`Scheduler()`** access. Document exceptions in code or module readme.

### Tight vs dual pathways with “toggles”

- **Recommended default (tight):** Treat the table above as the **product** policy. Do **not** add **runtime** feature flags that switch whether gameplay may bypass **`Manager`** or whether engine code must use **`Manager`**. Those flags multiply test combinations and let shipping behaviour drift from what developers run locally.
- **Acceptable escape hatches:**
  - **Compile-time** switches (e.g. tests, editor-only tools, `SPINDLE_*` internal guards) that **exclude** ambiguous paths from **release** builds.
  - **Explicit, reviewed** one-off registrations for a named subsystem, still on the **same** scheduler graph.
- **Avoid:** “Both styles available everywhere, turn off strictness in config” unless you accept **higher QA cost** and **weaker** guarantees on duplicate ticks and ordering.

**Summary:** Keep the **authority** tight (**one** loop, **one** graph). Keep **registration** disciplined (gameplay vs engine **surfaces**, duplicate-tick rule). Prefer **not** to make strictness optional at **runtime**; use **compile-time** or **policy** docs instead.

---

## Spindle product direction (next-generation goals)

Spindle targets a **modern** runtime suitable for **streamed procedural generation**, **math-heavy** simulation, and **generative AI** for NPC dialogue (among other features). Those concerns **do not** relax the non-negotiables above; they **constrain how** asynchronous, high-latency, or non-deterministic work attaches to the engine:

- Keep the **main-thread frame graph thin**; run heavy maths and proc-gen **kernels** under **jobs** at **documented** sync points.
- Treat **streaming / procedural pipelines** as owned services with **clear lifecycle**, not unbounded work inside tick callbacks.
- Treat **generative AI** as an **async service** (budgets, fallbacks), not a blocking per-frame **`UpdateVariable`** body.
- Strengthen **ownership** and the **duplicate-tick** rule as more subsystems appear; add **domain observability** (queues, latency, memory) as features land.

**Full text:** [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md).

---

## Open decisions (game manager implementation)

The following still need a **recorded** choice before the global **`Manager`** and gameplay registration story are **complete** in code. Detail may move into [game-manager-spec.md](game-manager-spec.md) as options are locked.

1. **Registration wiring** — How **`Manager`** obtains **`UpdateScheduler`** and whether implementation uses a **thunk**/internal lists vs **per-callback** registration (see item 2). **Single update authority** is already **decided** (§2 above); this item is **mechanics only**.

2. **`Manager` implementation mechanics** — **Thunk** (one handler per phase iterating internal lists) vs **per-callback** registration on **`UpdateScheduler`** (likely requires **unregister** or clear). *Policy is already decided:* gameplay uses **`Manager`**; engine uses **`Scheduler()`** directly—this item is **only** how the façade is built.

3. **Identity and unregister** — Stable handles or ids; behaviour when unregistering **during** a tick (defer vs immediate).

4. **`Manager::tick`** — Separate phase after fixed simulation and before render vs **scheduler-only** work.

5. **When registration is allowed** — Only after **`startUp`** / before first frame vs anytime at runtime; where the app registers (**Application**, **Sandbox**, future game layer)—avoid static init registering before the loop exists.

6. **Pause and time scale** — Policy for optional **`Manager::tick`** and any non-scheduled logic when **`TimelineClock`** is paused or scaled.

7. **Threading** — Main-thread-only callbacks unless documented; rules for jobs touching game state.

8. **Surface area of `Manager`** — What **`Manager`** owns vs parallel modules (scene, future ECS, scripts)—**not** decided here.

9. **Callback API shape** — Function pointers vs **`std::function`** vs handles (ABI and dependency trade-offs).

**Smallest set to unblock coding:** choose (2) thunk vs per-callback implementation for **`Manager`**, choose (1) how **`Manager`** gets **`UpdateScheduler`**, then (4) whether **`Manager::tick`** exists. Remaining items follow.

---

## See also

- [decision_factors.md](decision_factors.md) — trade-offs and context; includes a **Decided outcomes** summary aligned with this file.
- [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md) — streaming proc-gen, async AI dialogue, math-heavy workloads vs frame authority.
- [game-manager-update-spec.md](game-manager-update-spec.md) — implementation story and acceptance criteria for coding work.

## Book reference

- Gregory, *Game Engine Architecture*, 3rd ed. — Ch 6 (engine support systems), Ch 7 (resources and file system), Ch 8 (game loop and time), Ch 10 (debugging and development). Local copy: `docs/private/game-engine-architecture-3rd.pdf`.
