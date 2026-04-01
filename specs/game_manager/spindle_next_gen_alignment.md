# Spindle — next-generation engine alignment

**Status:** strategic design intent (documentation). Complements [game_manager_architecture_decisions.md](game_manager_architecture_decisions.md) and [decision_factors.md](decision_factors.md).

Spindle is intended as a **modern** engine suitable for **streamed procedural generation**, **math-heavy** simulation, and **generative AI** for NPC dialogue (among other features). The decisions below **do not replace** the non-negotiables (subsystem lifecycle, single update authority, explicit contracts, deliberate parallelism, observability). They **constrain how** heavy, asynchronous, or non-deterministic work attaches to that spine.

---

## 1. Thin, predictable frame graph

- **`EngineLoop::RunOneFrame`** remains the **single authority** for per-frame **ordering**. The main thread’s scheduled path should stay **thin**: orchestration and **bounded** simulation work, not unbounded procedural or network-heavy tasks every tick.
- **Heavy maths** (noise, mesh processing, large linear algebra batches) should run under the **job system** at **documented** sync points, not as ad-hoc background threads or duplicated tick paths.

---

## 2. Streamed procedural generation as a pipeline

- Procedural generation and world streaming are **first-class pipelines**: chunk/region **lifecycle**, **async I/O**, **job** completion, and **drain points** in the loop (e.g. resource/streaming ticks) — not “extra” unrelated **`RegisterVariable`** bodies that perform disk or network work inline.
- **Ownership:** one **logical controller** per concern (e.g. region generation driver) to avoid duplicate registration of the same procedural work across **`Manager`** and **`Scheduler()`** — see duplicate-tick policy in [game-manager-spec.md](game-manager-spec.md).
- **Determinism:** define what must be **seeded / reproducible** for gameplay and networking vs what may vary (tooling, previews).

**Related specs (roadmap):** [resource-pipeline-spec.md](../resource-pipeline-spec.md), [async-io-dispatcher.md](../current/async-io-dispatcher.md) (as implemented), [virtual-filesystem-and-file-sources.md](../current/virtual-filesystem-and-file-sources.md).

---

## 3. Generative AI (NPC dialogue) — async service, not hot tick

- **LLM / generative inference** is **latency-spiky**, often **non-deterministic**, and may involve **network**, **safety filters**, and **caching**. It must **not** be implemented as a naive per-frame **`UpdateVariable`** body that blocks or allocates unbounded work on the main thread.
- **Pattern:** an **async dialogue / AI request service** (jobs + completion queue or message hand-off) with **budgets** (in-flight limits, timeouts, token caps), **fallback** content when generation is slow, and **clear ownership** of dialogue state (parallel modules; not necessarily inside **`Manager`** core).
- **`Manager`** may **schedule** or **poll completion** of gameplay-facing results; the **inference engine** itself is not “just another tick callback.”

---

## 4. Math-heavy workloads

- Treat **SIMD-friendly**, **data-oriented** hot paths as **domains** (geometry, noise, animation sampling) with explicit **job** boundaries and **allocator** rules (frame arena vs job-local scratch) so they do not fight **single-frame** memory models.
- Prefer **struct-of-arrays** and cache-aware layouts where profiling demands; document conventions next to [mathematics-library.md](../current/mathematics-library.md).

---

## 5. Duplicate ticks and ownership at scale

- With streaming and AI, **logical systems** multiply. Enforce **one owner per concern** (chunk generator, dialogue pipeline coordinator, etc.) and prefer **commands/events** between modules over many registrations that all “touch” the same feature.
- The existing rule stands: **one registration pathway per logical system** (gameplay via **`Manager`**, engine via **`Scheduler()`** where appropriate) — see [decision_factors.md § Decided outcomes](decision_factors.md#decided-outcomes-spindle).

---

## 6. Observability beyond the baseline

- Extend **logging** and **frame profiling** with **domain metrics** as subsystems land: queue depths (streaming, jobs), AI request latency, generation stalls, memory high-water — especially for **streaming** and **async** paths.
- **References:** [frame-profiler.md](../current/frame-profiler.md), [debug-profiling-tools.md](../current/debug-profiling-tools.md).

---

## 7. ECS and data-oriented gameplay (intent)

- A future **ECS** or **data-driven** layer is **orthogonal** to **`Manager`**: **`Manager`** (or equivalent façade) orchestrates **when** systems run; **stores** hold authoritative gameplay state. Spindle does not mandate ECS in this document; when added, keep **tick orchestration** and **data ownership** boundaries explicit.

---

## 8. Implementation tracking

- **Game manager wiring:** [game-manager-update-spec.md](game-manager-update-spec.md).
- **Public architecture snapshot:** [docs/public/architecture.md](../../../public/architecture.md).

---

## 9. Update ordering (GEA)

Heavy **jobs** and **pipelines** still integrate at **named** points in **`RunOneFrame`**; **within** each **`UpdateScheduler`** list, default order is **insertion order**. Prefer **extra phases** or **dependency tiers** (GEA §16.6.3.2 **bucketed** updates) over ad-hoc numeric priorities—see [decision_factors.md](decision_factors.md#strict-insertion-order-vs-priority).

---

## References

- Gregory, *Game Engine Architecture*, 3rd ed. — Ch 7–8 (resources, game loop), Ch 4 (parallelism), **Ch 16 §16.6.3–§16.6.3.2** (phased / bucketed game object updates). Local: `docs/private/game-engine-architecture-3rd.pdf`.
