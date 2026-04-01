### Specifications index

**As-implemented (current codebase):**

- [`current/README.md`](current/README.md) — one specification per system **as it exists today** (behaviour, files, limitations).

**Planned upgrades (future work):**

The table below lists **roadmap** specifications; they are not commitments that the code already matches.

---

### Planned upgrade specifications

This section holds **specification documents** for major engine upgrades that are **not yet fully implemented** (or are only partially present). Each document describes goals, scope, interfaces, ordering, and acceptance criteria so implementation can proceed without ad-hoc design in code reviews.

These specs align with the early chapters of *Game Engine Architecture* (Gregory, 3rd ed.) in spirit—particularly tooling, parallelism, support systems, resources, and the game loop—but they are **Spindle-specific** and may diverge where the book is descriptive rather than prescriptive.

| Document | Topic |
|----------|--------|
| [runtime-subsystems-spec.md](runtime-subsystems-spec.md) | First-class runtime subsystems (render, audio, input, physics) |
| [platform-layer-spec.md](platform-layer-spec.md) | OS window, message pump, input sampling, timing integration |
| [resource-pipeline-spec.md](resource-pipeline-spec.md) | Async loading, failure handling, pack files / archives |
| [resource-acquisition-blocking-and-async-spec.md](resource-acquisition-blocking-and-async-spec.md) | Blocking vs non-blocking `Acquire` façades over one pipeline |
| [game_manager/game-manager-spec.md](game_manager/game-manager-spec.md) | Game-world orchestration above the raw `Manager` singleton |
| [game_manager/game-manager-update-spec.md](game_manager/game-manager-update-spec.md) | Implementation story: wire `Manager` façade to `UpdateScheduler`, API, tests |
| [game_manager/game_manager_architecture_decisions.md](game_manager/game_manager_architecture_decisions.md) | Engine-wide non-negotiables (GEA-aligned) and open game-manager decisions |
| [game_manager/decision_factors.md](game_manager/decision_factors.md) | Trade-offs; **Decided outcomes** table (locked registration policy) |
| [game_manager/spindle_next_gen_alignment.md](game_manager/spindle_next_gen_alignment.md) | Strategic alignment: streaming proc-gen, async AI dialogue, math-heavy vs frame authority |
| [tools-and-asset-pipeline-spec.md](tools-and-asset-pipeline-spec.md) | Content tools, conditioning, and build integration |

**Status:** specifications only; implementation may lag or differ until each spec is marked *Implemented* in its header.
