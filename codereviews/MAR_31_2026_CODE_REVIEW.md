# MAR 31 2026 — CODE REVIEW

Snapshot of engine status, alignment with *Game Engine Architecture* (3rd ed., Jason Gregory), and suggested focus. This note reflects the repository state at the time of writing, not a formal audit.

---

## Context

The reference PDF (`game-engine-architecture-3rd.pdf`) was not present in the workspace when this review was produced; chapter mapping uses the standard third-edition structure (e.g. publisher / [gameenginebook.com](https://www.gameenginebook.com/toc.html) TOC).

---

## Project status (concise)

**In good shape**

- **Engine support systems (GEA Ch 6)** — `ISubsystem`, `EngineBootstrap`, explicit start-up and shut-down order; see `docs/public/subsystems.md`.
- **Parallelism (GEA Ch 4)** — job system and subsystem wiring.
- **3D math (GEA Ch 5)** — core types, primitives, SIMD helpers, broad unit test coverage.
- **Resources and filesystem (GEA Ch 7)** — VFS, loose sources, paths, resource manager, async I/O (subject to ongoing branch work).
- **Game loop and time (GEA Ch 8)** — `EngineLoop`, config-driven timing, frame arena, `UpdateScheduler`, profiling hooks.
- **Foundations** — configuration, strings / UTF-8, allocators, logging, automated tests.

**Gaps**

- **Rendering (GEA Ch 11)** — stubs only; no full graphics pipeline in tree at review time.
- **Gameplay orchestration** — [docs/private/specs/game_manager/game-manager-spec.md](../specs/game_manager/game-manager-spec.md) still describes a placeholder `Manager`; acceptance criteria there remain open.
- **Documentation** — public specs under `docs/public/specs/` had been removed on an active branch; risk of drift between code and published docs until that is reconciled.

**Entry path**

- `Application::Run` uses `EngineLoop` (full bootstrap path).
- `Initialiser::Init()` remains a minimal illustration (single subsystem, immediate shut-down); treat as sample wiring unless it is reconnected to the main runner.

---

## Where this sits in the book (GEA 3rd ed.)

Roughly **end of Section II (low-level systems)** for *started* work: parallelism, math, support systems, resources / filesystem, and game loop are all represented to varying depth.

**Section III** (graphics, animation, physics, audio) and **later gameplay chapters** are largely **not** implemented yet: no real renderer, no animation system, no physics/collision layer, no audio stack, and gameplay foundations are only sketched.

In short: **late Section II, at the threshold of Section III**, with Ch 11 (rendering) and Chs 15–16 (gameplay) still ahead.

---

## Recommended next focus

1. **Primary recommendation — game manager / orchestration**  
   Implement the direction in [docs/private/specs/game_manager/game-manager-spec.md](../specs/game_manager/game-manager-spec.md): register tickable processes, clarify ordering with `UpdateScheduler` and `EngineLoop`, and move `Manager` off a placeholder singleton. This solidifies the game loop chapter’s practical use and prepares gameplay-layer work without requiring a renderer first.

2. **If closing out foundation work**  
   Finish stabilising resources, VFS, and async I/O on the current branch (GEA Ch 7), then restore or refresh public spec snippets so the deleted `docs/public/specs` material does not leave permanent gaps.

3. **If the goal is visible output**  
   Begin Ch 11: minimal window / presentation and a real render phase replacing stubs. Larger scope than (1) or (2).

**Practical default:** unless pixels on screen are the immediate priority, prefer **(1)** — scoped, matches the existing private spec, and avoids duplicate or ambiguous tick paths between `Manager` and `UpdateScheduler`.

---

## Related documents

- `docs/public/subsystems.md` — subsystem pattern and bootstrap rules.
- [docs/private/specs/game_manager/spindle_next_gen_alignment.md](../specs/game_manager/spindle_next_gen_alignment.md) — strategic engine direction (streaming proc-gen, async AI, math-heavy).
- [docs/private/specs/game_manager/game-manager-spec.md](../specs/game_manager/game-manager-spec.md) — orchestration goals and acceptance criteria.
- `docs/private/specs/current/gea-third-edition-gap-analysis-and-proposals.md` — longer GEA gap analysis (if maintained).
