### Specification: resource acquisition — blocking and non-blocking paths

**Status:** implemented (core API — priorities/budgets/cancellation remain future work)  
**Related:** [resource-pipeline-spec.md](resource-pipeline-spec.md), `Resources/ResourceManager.h`, `current/resources-and-loaders.md`

---

### 1. Purpose

Define how Spindle exposes **two** ways to drive the **same** resource pipeline:

1. A **blocking** (synchronous) path, suitable for tools, bootstrapping, tests, small assets, and explicit load screens—where the caller is willing to wait until a resource reaches a terminal state before returning.
2. A **non-blocking** (asynchronous) path, suitable for **shipped gameplay** and **runtime streaming**—where requests complete **across frames**, with visible **`Loading` → `Loaded` / `Failed`** transitions and without **unbounded** waits inside a single call on the main thread.

This document does **not** replace the resource pipeline or loader contracts; it constrains **public API shape** and **threading expectations** on top of them.

---

### 2. Goals

- **Single pipeline:** blocking and non-blocking entry points share **one** implementation: same `ResourceId` rules, same `IResourceLoader` pipeline (`LoadRaw` → `ResolveDependencies` → `Finalise` → `OnLoaded` / `OnUnload`), same refcounting, same `TickStreaming` (or successor) as the completion drain unless a later spec narrows that.
- **Explicit states:** non-blocking acquisition must surface **`Loading`** (and **`Failed`**) so gameplay code never relies on undefined behaviour while bytes are in flight.
- **Documented blocking semantics:** any API that **may block** must be named or documented so callers know they must not use it for large streaming work on the main thread during active gameplay.
- **Extensibility:** leave room for **priorities**, **per-frame budgets**, and **cancellation** on the async path without redesigning handles or IDs.

### 3. Non-goals

- Replacing GPU upload policy (remains in loader hooks per [resource-pipeline-spec.md](resource-pipeline-spec.md)).
- Mandating a particular job-system or fibre integration for finalisation (may be specified when the async path is implemented).
- Networked asset delivery (out of scope unless merged with a future delivery spec).

---

### 4. Principles

#### 4.1 One mechanism, two façades

- **Do not** maintain two independent loading systems with different rules.
- The **non-blocking** path owns the **truth** of progress: submission, pending queues, completion, and failure.
- The **blocking** path should be implementable as: **submit the same work**, then **wait** until **`Loaded` or `Failed`** using a **documented** wait strategy (e.g. pump streaming ticks on the current thread, or block on a sync primitive that the engine documents—prefer **driving `TickStreaming` from a known place** over ad-hoc spinning in random subsystems).

#### 4.2 Where finalisation runs

- Loader **finalisation** that touches **main-thread-only** services (e.g. graphics, scripting VM) must complete on the **agreed** thread (typically the **main** or **render** thread). Workers may **read bytes** only; **finalise** on the contract thread unless a subsystem spec explicitly allows otherwise.

#### 4.3 Main thread and hitches

- **Blocking `Acquire`** (or equivalent) **may stall** the calling thread for as long as I/O and finalisation take. That is acceptable **only** when the caller expects it (tools, load screens, small assets).
- **Non-blocking** acquisition must **not** require callers to spin in a tight loop on the main thread without **yield**, **budget**, or integration with the frame loop; the spec for the concrete API should describe how progress is driven (e.g. **`TickStreaming`** each frame).

---

### 5. Blocking path (synchronous acquisition)

**Intent:** ergonomics and compatibility with code that wants a **pointer after the call returns**.

**Requirements:**

- Must be clearly identifiable in API and docs (e.g. `AcquireSync`, `AcquireBlocking`, or `Acquire` with an explicit policy enum—exact names are implementation choices).
- Documentation must state that call duration is **bounded only by asset size and hardware**, not by a frame budget.
- Recommended uses: **editor** tooling, **unit tests**, **initialisation** before the main loop, **load-screen** phases, and **tiny** assets where hitch risk is negligible.

**Anti-patterns:** calling blocking acquisition on the main thread for **large** or **unpredictable** assets during live gameplay without a load screen.

---

### 6. Non-blocking path (asynchronous acquisition)

**Intent:** runtime streaming and overlap with simulation and rendering.

**Requirements:**

- **Submit** a load (refcount transition consistent with existing rules—see [resource-pipeline-spec.md](resource-pipeline-spec.md) §4).
- Expose **`Loading`** until I/O and main-thread finalisation complete; then **`Loaded`** or **`Failed`**.
- **`Acquire` / handle** semantics must define behaviour when the user dereferences or uses a handle while **`Loading`** (e.g. invalid / null until ready, or separate accessor—implementation choice, must be **consistent** and **safe**).
- Completion is **driven over frames** via **`TickStreaming`** (or a renamed successor) and/or an explicit **process** API on `ResourceManager`.

**Future extensions (same spec family):**

- **Priorities** (e.g. visible assets before background).
- **Per-frame budgets** (max bytes or max time spent in streaming tick).
- **Cancellation** when refcount drops to zero during **`Loading`**, aligned with existing cancel semantics for in-flight I/O.

---

### 7. Relationship to current code

- Today’s **`ResourceManager::Acquire`** template and **`TickStreaming`** are steps toward this split; **as-implemented** behaviour is described under `docs/public/specs/current/resources-and-loaders.md`.
- This document specifies the **target** public model once the non-blocking API is first-class and blocking is an explicit, documented wrapper (or separate entry point).

---

### 8. Acceptance criteria

- [x] Public API lists **blocking** and **non-blocking** acquisition with distinct names or parameters, and **user-facing** docs state when to use each.
- [x] Non-blocking path exposes **`Loading`** until terminal state; no silent blocking on the main thread **inside** the non-blocking API.
- [x] Blocking path is implemented **without** duplicating loader logic (shared **`acquireImpl`** core).
- [x] Tests cover **non-blocking** completion via **`TickStreaming`** and **blocking** vs **`Acquire`** alias; concurrent **`Loading`** refcount covered by existing acquire tests.
- [ ] **`Failed`** cleanup dedicated test (optional tightening).
- [x] `current/resources-and-loaders.md` updated when implementation matches this spec.

---

### 9. References

- [resource-pipeline-spec.md](resource-pipeline-spec.md) — pipeline, states, `TickStreaming`, archives.
- `docs/public/specs/current/resources-and-loaders.md` — as-implemented snapshot.
- Gregory, *Game Engine Architecture* (3rd ed.), runtime resource management and streaming discussion.
