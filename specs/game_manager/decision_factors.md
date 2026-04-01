# Decision factors (game loop and registration)

The sections below (**Single update authority** through **Cross-cutting factor**) are **inputs** that influence design—trade-offs and context, not policy by themselves.

**Authoritative policy** lives in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) and [game-manager-spec.md](game-manager-spec.md). **What we locked** for registration is summarised under **Decided outcomes** next.

---

## Decided outcomes (Spindle)

Locked **March 2026** (documentation); implementation of `Manager` may still lag.

| Topic | Decision |
|--------|----------|
| **Update authority** | **`EngineLoop::RunOneFrame`** is the **only** authoritative per-frame graph. No parallel game loops or alternate schedulers for the same class of simulation work. |
| **Registration surfaces** | **Two pathways, one scheduler:** gameplay-facing code registers via **`Manager`** (facade into **`UpdateScheduler`** when implemented). Engine-facing code may register directly on **`EngineLoop::Scheduler()`**. Both feed the **same** **`UpdateScheduler`** inside **`EngineLoop`**—not two authorities. |
| **Duplicate-tick rule** | Each **logical system** uses **exactly one** pathway. Do **not** register the same work through **`Manager`** and direct **`Scheduler()`** without a reviewed exception. |
| **Runtime toggles** | Do **not** use runtime flags to let gameplay bypass **`Manager`** or switch “strictness” in shipping builds. Use **compile-time** or tool-only escape hatches if needed. |
| **Rule of thumb** | Code that describes **player-facing simulation, modes, or game rules** → **`Manager`**. Code that integrates **engine services** (platform, render prep, streaming, jobs wiring) → **`Scheduler()`** directly, with a short comment naming the phase. |

**Rationale (short):** a stable façade for gameplay supports onboarding and future ECS/data-driven layers; direct scheduler use for engine hooks avoids pointless indirection; **one** loop keeps debugging and profiling honest.

**Implementation work** is tracked in [game-manager-update-spec.md](game-manager-update-spec.md).

### Spindle direction (streaming, AI, math-heavy)

Engine-wide intent for **next-generation** titles does **not** change the **Decided outcomes** table: single update authority and two registration surfaces remain. It **does** require that **procedural streaming**, **generative AI dialogue**, and **large numerical** workloads integrate via **pipelines**, **jobs**, and **async services** with **bounded** main-thread work—not by growing tick lists without ownership.

**Full text:** [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md).

---

## How Spindle resolves each factor (summary)

The rows below tie the **factor** sections that follow to **Spindle’s** documented position. They are **not** a substitute for [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) or [game-manager-spec.md](game-manager-spec.md).

| Factor (section below) | How Spindle resolves it |
|------------------------|-------------------------|
| **Single update authority** | **`EngineLoop::RunOneFrame`** is the only authoritative per-frame graph—see **Decided outcomes** and §2 in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md). |
| **Gameplay vs engine registration** | **Two registration surfaces**, **one** **`UpdateScheduler`**: gameplay via **`Manager`**; engine via **`EngineLoop::Scheduler()`**—not façade-only or reach-in-only globally. |
| **Duplicate-tick rule** | **Normative:** one pathway per **logical system**; no double-hooking the same work through **`Manager`** and **`Scheduler()`** without a reviewed exception. Enforcement starts with **convention and review**; asserts or ids may follow in implementation. |
| **Façade (`Manager` → scheduler)** | **`Manager`** is the **gameplay-facing** façade into the scheduler (once implemented); engine code is **not** forced through it for non–game-rule hooks. |
| **Direct scheduler + thin `Manager`** | **Both** apply: engine teams use **`Scheduler()`** directly where appropriate; gameplay uses **`Manager`** for guard rails. **`Manager`** stays **thin**—orchestration, not a dump for all engine services. |
| **Optional `Manager::tick`** | **Not yet locked** in code; if added, it must appear as a **named phase** in **`RunOneFrame`** and [architecture.md](../../../public/architecture.md)—see open items in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md). |
| **Strict insertion order vs priority** | **Default:** **insertion order** within each **`UpdateScheduler`** list (variable / fixed / rare). Prefer **extra phases** in **`RunOneFrame`** or **dependency buckets** (GEA §16.6.3) over arbitrary numeric priorities; if priority is ever added, **tie-breaking** and determinism must be specified—see **Strict insertion order vs priority** below. |
| **Where ECS / scene / scripting live** | **Out of scope** for the current **`Manager`** spec; a future **ECS** or data layer is **orthogonal** to **`Manager`** (orchestration vs stores)—see [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md) §7. |
| **Cross-cutting (team size, lifetime)** | Spindle opts for **explicit contracts**, **single update authority**, and **documented** registration policy early; **observability** grows with streaming, jobs, and AI—see **non-negotiables** in [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md). |

---

## Single update authority

- **Debuggability:** One graph means stack traces and profilers point to **known phases**; several ad-hoc paths mean “who ran first?” becomes tribal knowledge.
- **Determinism / repro:** Replays, tests, and network lockstep care about **repeatable order**.
- **Performance:** One scheduler can be **profiled and budgeted**; scattered updates hide hotspots.
- **Maturity of the codebase:** Early prototypes tolerate chaos; **shipping** or **multi-team** work pushes toward a **single owner**.

---

## Gameplay vs engine registration (façade vs reach-in)

- **Team boundaries:** Separate gameplay vs engine teams favour a **narrow façade** (contracts, reviews). A **single team** often accepts direct `Scheduler()` use for speed.
- **Turnover and onboarding:** A **stable API** shortens ramp-up; raw engine access needs **strong conventions** or docs.
- **Release cadence:** Fast iteration on **one executable** may favour reach-in; **middleware** or **multiple games** on one engine favour a façade.
- **ABI / DLL boundaries:** If gameplay is hot-loaded or in another module, a façade is easier to **version and freeze**.

**Note:** Spindle **resolved** this by adopting **both surfaces** under **single update authority** (see **Decided outcomes** above), rather than choosing only façade or only reach-in globally. Long-running or **async** work (streaming, generative inference) still uses **dedicated pipelines/services**—see [spindle_next_gen_alignment.md](spindle_next_gen_alignment.md).

---

## Duplicate-tick rule

- **Correctness:** Physics, animation, and AI bugs from double updates are **hard to spot** (intermittent, order-dependent).
- **Process cost:** Strict rules need **reviews, CI, or asserts**—cost you accept for fewer Heisenbugs.
- **Culture:** Some studios **assert** in debug; others rely on **code ownership** and blameless postmortems.
- **Scale:** More contributors ⇒ **stronger** enforcement (lint, single registration API).

---

## Façade (`Manager` → scheduler)

- **Cognitive load:** A façade gives gameplay devs **one place to learn**; cost is **maintaining** that layer and avoiding it becoming a god object.
- **Change frequency:** If **scheduler internals** churn, a façade **shields** gameplay; if stable, indirection may not pay off.
- **Testing:** Façades are easier to **mock** for gameplay tests than a web of direct registrations.

---

## Direct scheduler + thin `Manager`

- **Expertise:** Engine-savvy teams prefer **fewer layers**; juniors need **guard rails**.
- **Surface area:** Every direct registration is another **footgun** (wrong phase, double register).
- **Velocity vs safety:** Less glue ⇒ faster prototypes; more glue ⇒ fewer integration bugs at scale.

---

## Optional `Manager::tick`

- **Separation of concerns:** Modes, flow, high-level state sometimes do not fit variable / fixed / rare buckets cleanly—either a **dedicated tick** or you **overload** scheduler semantics.
- **Clarity:** One mechanism is simpler until **orchestration** logic bloats scheduler callbacks.
- **Ordering:** If “after simulation, before render” is always the same, a **named phase** can be clearer than abusing a bucket.

---

## Strict insertion order vs priority

### What *Game Engine Architecture* emphasises (3rd ed.)

Gregory does **not** prescribe a global numeric **priority queue** for arbitrary gameplay callbacks. Instead:

- **Phased updates (§16.6.3.1):** work runs in **explicit order** in the main loop; game logic may need **multiple hooks per frame** at **different points** (e.g. before vs after animation/physics-related steps). Order is about **where in the frame**, not a loose “priority” number.
- **Object / subsystem dependencies (§16.6.3):** when **A must be updated before B**, that is a **dependency** problem. The book discusses **bucketed updates** (§16.6.3.2): partition objects into **tiers** (e.g. roots, then children) consistent with a **dependency forest**, and process tiers in order—**topological** layering, not arbitrary float priorities.
- **Batched subsystem work:** low-level engines (animation, physics, etc.) are updated in **batch** in a **fixed** sequence in the loop for performance and correctness.

So “**insertion order vs priority**” in a generic scheduler is a **trade-off**; the book’s spirit is **explicit phases** + **dependency-respecting order**, with **callbacks registered only for phases they need**.

### How Spindle aligns

- **`UpdateScheduler`** already implements **coarse phases**: **variable**, **rare**, **fixed**—aligned with **multiple timescales** in the loop (`Spindle/src/Spindle/Engine/EngineLoop.cpp`), similar in spirit to **phased** updating at a **coarser** grain than full game-object hooks.
- **Within each phase list**, Spindle’s **default** is **insertion order** (registration order). That is **deterministic** and matches the book’s preference for **predictable** ordering when a full dependency graph is not yet modelled.
- **Prefer** adding a **named phase** in **`RunOneFrame`** (or splitting work across variable/fixed/rare correctly) or introducing **buckets** / **dependency tiers** for inter-object order **before** adopting a **numeric priority** system for gameplay callbacks.
- If **priority** is introduced later (designer tooling, plugins), it must come with **documented tie-breaking**, **determinism** guarantees, and **debug tooling**—and must not replace **explicit** engine phase ordering in the loop.

**Book references:** *Game Engine Architecture*, 3rd ed., §8 (game loop), §16.6.3–§16.6.3.2 (updating game objects, phased and bucketed updates). Local PDF: `docs/private/game-engine-architecture-3rd.pdf`.

---

## Where ECS / scene / scripting live

- **Ownership of truth:** ECS wants systems + stores; OOP wants objects; mixing without rules ⇒ **two writers** to the same state.
- **Pipelines:** Tools, networking, and save games care **where** canonical state lives.
- **Organisational:** Who **owns** the module (gameplay, engine, tools) drives **who can break whom** at review time.
- **Migration path:** Greenfield can pick one model; **brownfield** often needs **explicit boundaries** (e.g. scripting only reads ECS, or only events cross layers).

---

## Cross-cutting factor

**Team size** and **expected lifetime of the engine** amplify almost all of the above: small, short projects optimise **velocity**; large or long-lived engines optimise **explicit contracts**, **single authority**, and **enforcement**—even at the cost of more code and process.
