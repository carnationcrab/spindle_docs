### Gap analysis vs *Game Engine Architecture* (3rd ed., Gregory)

This document compares Spindle’s **as-implemented** specifications in this folder with the structure and expectations of *Game Engine Architecture* (CRC Press, third edition, 2019). It is **not** a claim that every chapter of the book applies to Spindle’s scope; it is a checklist of what the book treats as normal for a full commercial engine versus what the current specs and code path cover.

**How to read the table:** *Alignment* summarises where Spindle already matches the book’s typical advice. *Gaps / risks* lists mismatches, omissions, or places the book explicitly warns about. *Proposed upgrades* are concrete documentation or engineering directions—many overlap with `docs/public/specs/` roadmap specs.

---

### Part I — Foundations (Chapters 1–5)

| Book chapter | Topics (abbrev.) | Alignment with Spindle | Gaps / risks | Proposed upgrades |
|--------------|------------------|-------------------------|--------------|-------------------|
| **1** Introduction | Engine vs game, genres, runtime architecture, tools pipeline | Clear separation of DLL, client `CreateApplication`, and tests; subsystem ordering is explicit (`subsystem-lifecycle.md`). | Book’s “tools and asset pipeline” is only lightly reflected in **current** specs (see parent `tools-and-asset-pipeline-spec.md`). | Keep **runtime** specs in `current/`; treat conditioning, DCC export, and dependency-driven builds as **separate** tracked specs so “engine” does not silently include pipeline assumptions. |
| **2** Tools of the trade | VCS, IDEs, profilers, leak detection | Profiling: `frame-profiler.md`, `debug-profiling-tools.md`. | No spec for ASan/UMR, leak tooling, or CI integration with engine tests. | Add a short **“tooling expectations”** note (or extend `automated-test-framework.md`) for debug sanitizers and profiler capture in CI—not necessarily engine code. |
| **3** Software engineering | C++ practice, errors, memory layout, hardware | `memory-and-allocators.md`, `containers.md`, `core-settings-and-dll-abi.md`; tests use assertions. | `SETTINGS.h` vs `ConfigDatabase`: two configuration layers; book stresses **single** coherent engine configuration story. `Core.h` is Windows-only (`#error` elsewhere). | Document **which** layer owns tuning at runtime (`ConfigDatabase` vs compile-time `SETTINGS.h`); extend `configuration-database.md` with a “wiring contract” once `EngineLoop` consumes config. |
| **4** Parallelism | Threads, sync, lock pitfalls, SIMD, GPGPU intro | `job-system.md` matches the book’s “kick job / wait / counter” idea; math SIMD folders exist (`mathematics-library.md`). | Book stresses **work-stealing**, **avoiding per-frame thread spawn**, and careful integration with the game loop (`8.6`, `4.8`). Spindle’s job queue is **global LIFO**, no stealing; `Manager::tick` not in loop (`engine-loop-and-frame-context.md`). | Roadmap: work-stealing or per-domain queues; schedule jobs from `UpdateScheduler` or a dedicated **sync point** spec; avoid growing the thread pool per frame (already avoided—keep that invariant in docs). |
| **5** 3D math | Vectors, matrices, quaternions, RNG | Strong coverage in `mathematics-library.md` and tests. | Book’s **quaternion component order** (`[x y z w]` vs `[w x y z]`) is a common integration bug when interoping with APIs—worth a one-line **convention** in `mathematics-library.md` if not already in headers. | Add explicit **convention** (row-vector vs column, quaternion layout) next to public math API docs. |

---

### Part II — Low-level engine systems (Chapters 6–10)

| Book chapter | Topics (abbrev.) | Alignment with Spindle | Gaps / risks | Proposed upgrades |
|--------------|------------------|-------------------------|--------------|-------------------|
| **6.1** Subsystem start-up / shut-down | Order, dependencies, avoiding static init order | `EngineBootstrap` with explicit order and reverse shut-down; `ISubsystem` rule: no work in ctors (`subsystem-lifecycle.md`). Matches the book’s warning about **static initialization** and manual ordering. | Book also discusses singleton lifetime and destruction order—`Manager` global must remain consistent with bootstrap order. | Document **destruction** ordering guarantees next to `ManagerSubsystem` (already reverse-shutdown); avoid new globals with side effects in static init. |
| **6.2** Memory | Stack/pool, aligned alloc, frame/double-buffered allocators, fragmentation | `SingleFrameAllocator`, `DoubleBufferedAllocator`, pool/stack types; `AlignedAlloc` for frame arena (`memory-and-allocators.md`). | Book ties resource placement and **fragmentation** to long-running heaps; Spindle still allows general `malloc`/`new` alongside custom allocators. | Optional: document **intended** allocation domains (game vs engine vs tools); consider a future “memory budget / leak stats” hook as in book §10.9. |
| **6.3** Containers | Engine-friendly containers | `containers.md` documents `DynamicArray`, `HashMap`, etc., with `IAllocator`. | Book warns about iterator invalidation and cache behaviour—rely on header discipline and tests. | No change required unless profiling shows container hot spots; then add **Big-O / invalidation** notes per container header. |
| **6.4** Strings | IDs, UTF-8, localization | `StringId` / `ResourceId`, UTF-8 helpers (`strings-and-utf8.md`). | Book §6.4.4–6.4.6: **localization database**, never display raw literals, RTL and string length variation—**not** in current specs. | Add a **localization / string table** roadmap spec (or section in `configuration-database.md`) before shipping UI-heavy content. |
| **6.5** Engine configuration | Options, debug vs ship, CVars-style | `ConfigDatabase` + CLI (`configuration-database.md`). | **Not wired** into `EngineLoop` or `SETTINGS.h`—risk of drift between build-time and runtime settings. | **Upgrade:** load `ConfigDatabase` early in `Application` / `EngineLoop::StartUp`, with defined precedence: defaults → file → CLI → developer overrides. |
| **7** Resources & file system | VFS, loaders, registry, async, GUIDs, lifetime | `VirtualFileSystem`, mounts, `ResourceManager` + refcount, `AsyncIoDispatcher` (`virtual-filesystem-and-file-sources.md`, `resources-and-loaders.md`, `async-io-dispatcher.md`). | Book: composite resources, referential integrity, **async streaming** during gameplay; `Acquire` is **synchronous**; `TickStreaming()` empty; `ArchiveFileSource` stub. | Implement `resource-pipeline-spec.md`: complete archive source; drain async loads in `TickStreaming`; dependency resolution in `ResolveDependencies`. |
| **8** Game loop & time | Loop styles, timelines, dt, fixed step, multiprocessor | `FrameClock` / `TimelineClock`, `DtGuards`, fixed step + `interpolationAlpha`, `UpdateScheduler` (`engine-loop-and-frame-context.md`, `time-timers-and-clocks.md`, `update-scheduler.md`). | **Windows:** book §8.3.1 message pump **interleaves** OS messages with game; `Platform::PumpMessages()` is a **no-op** (`platform-layer.md`). `PumpMessages` is called from **`Run` and `RunOneFrame`**—potential double-call semantics to review. | Implement `platform-layer-spec.md`: real `PeekMessage`/`DispatchMessage` loop policy; decide **one** pump site; document precedence (OS vs game). |
| **8.6** Multiprocessor loops | Thread pools, jobs, scatter/gather | `JobSystemSubsystem` + `FrameContext::jobs`. | Book: job system should back **scatter/gather** without spawning threads per batch; Spindle has persistent workers but **no** first-class integration of jobs into scheduler phases. | Define **phases** (e.g. after fixed update, before render) where jobs may run; document barriers (`Wait`) vs frame allocator lifetime. |
| **9** Human interface devices | Polling, events, dead zones, output | Not described in **current** specs (no input subsystem). | Full gap relative to a playable title. | `runtime-subsystems-spec.md` + `platform-layer-spec.md`: input sampling, event queue vs poll, rebind layer. |
| **10** Debugging & development | Log, debug draw, console, pause, cheats, capture, profiling, memory stats | Logging (`entry-point-logging-and-build-modes.md`); `FrameProfiler`; `StopWatch` (`debug-profiling-tools.md`). | Book’s **debug draw**, **in-game console**, **pause/single-step** (beyond `TimelineClock`), **screenshots/video**, **memory stats**—mostly absent as systems. | Incremental: expose **pause/single-step** through a single debug façade; optional GPU markers later; memory stats hook aligned with book §10.9. |

---

### Part III — Graphics, motion, and sound (Chapters 11–14)

| Book chapter | Topics (abbrev.) | Alignment with Spindle | Gaps / risks | Proposed upgrades |
|--------------|------------------|-------------------------|--------------|-------------------|
| **11–14** Rendering, animation, collision/physics, audio | Full subsystems | `engine-loop-and-frame-context.md` notes an empty renderer scope. | **Expected gap** for an early engine core; not “wrong,” but **not comparable** to the book’s depth here. | Track each as a **major subsystem** in `runtime-subsystems-spec.md` (or split specs per domain) before implementing GPU/audio/physics. |

---

### Part IV — Gameplay (Chapters 15–16)

| Book chapter | Topics (abbrev.) | Alignment with Spindle | Gaps / risks | Proposed upgrades |
|--------------|------------------|-------------------------|--------------|-------------------|
| **15–16** Gameplay foundations | World, objects, data-driven design, editor, streaming, events, scripting | `Manager` is a placeholder (`manager-singleton.md`); no gameplay object model in **current** specs. | Book §16.8 events and §16.7 concurrent updates need a **clear object model** first. | `game_manager/game-manager-spec.md` + future specs for components/entities, events, and scripting—**after** loop, jobs, and resource loading are stable. |

---

### Part V — Conclusion (Chapter 17)

| Book chapter | Topics (abbrev.) | Alignment with Spindle | Gaps / risks | Proposed upgrades |
|--------------|------------------|-------------------------|--------------|-------------------|
| **17** “There’s more” | Networking, movies, etc. | Not in scope of **current** folder. | Useful as a **backlog reminder** only. | Keep out of `current/` unless you add a named subsystem; avoids spec bloat. |

---

### Cross-cutting: what is “wrong” vs “missing”

- **Wrong** is too strong for most items: Spindle’s **documented** limitations (sync loads, no platform pump, empty streaming tick) are consistent with an incremental core. The main **design risks** called out by the book are: **hidden hitches** from synchronous `Acquire`, **double message-pump** call sites once Win32 is real, and **configuration split** across `ConfigDatabase` and `SETTINGS.h` without a single precedence rule.
- **Missing** relative to the book is expected in **HID, rendering, animation, physics, audio, gameplay object model, localization, and tools pipeline**—your `docs/public/specs/` roadmap already names several of these.

---

### Suggested priority order for upgrades (documentation + code)

1. **Platform layer and message pump** — unlocks correct Windows behaviour and clarifies pump call count (`platform-layer-spec.md`).
2. **Resource loading** — implement `TickStreaming` + archive source to match book §7.2.2.6–7.2.2.7 (`resource-pipeline-spec.md`).
3. **Configuration wiring** — single precedence story from CLI/file into loop (`configuration-database.md` + `EngineLoop`).
4. **Job system integration** — phases and barriers with frame/double-buffered memory (`job-system.md` + `engine-loop-and-frame-context.md`).
5. **Input subsystem** — minimal HID path (`runtime-subsystems-spec.md`).
6. **Debug tooling** — build on `FrameProfiler` toward book §10 (draw/console/memory as needed).

---

### References

- Gregory, J., *Game Engine Architecture*, 3rd ed., CRC Press / Taylor & Francis, 2019.
- Spindle **as-implemented** index: [`README.md`](README.md).
- Spindle **roadmap** specs: [`../README.md`](../README.md).
- Spindle **next-generation direction** (streaming procedural generation, async generative AI dialogue, math-heavy workloads vs frame authority): [`../game_manager/spindle_next_gen_alignment.md`](../game_manager/spindle_next_gen_alignment.md).
