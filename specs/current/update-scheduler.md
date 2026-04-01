### Specification: update scheduler (as implemented)

**Scope:** `Spindle/src/Spindle/Engine/UpdateScheduler.h`, `UpdateScheduler.cpp`

---

### Purpose

Registers **function-pointer** callbacks (no captures) for three rates:

- **Variable** — every frame: `void (*)(FrameContext&)`
- **Fixed** — fixed timestep: `void (*)(double fixedDt, FrameContext&)`
- **Rare** — when accumulated game time exceeds **`periodSeconds`**: `void (*)(FrameContext&)`

---

### Registration rules

- **`RegisterVariable` / `RegisterFixed`**: ignore null pointers.
- **`RegisterRare`**: ignores null or non-positive **`periodSeconds`**.

---

### Tick behaviour

- **`TickVariable`** — invokes all variable callbacks in registration order.
- **`TickFixed`** — invokes all fixed callbacks with the same **`fixedDt`** argument.
- **`TickRare`** — adds **`frame.dtGame`** to each entry’s accumulator; fires when accumulator ≥ period, then subtracts one period.

---

### GEA alignment (ordering)

*Game Engine Architecture* (3rd ed., Gregory) stresses **phased** updates and **explicit** main-loop order (Ch 8, Ch 16 §16.6.3): subsystem and game-object work runs in **defined phases**; when objects depend on each other, **bucketed** (tiered) updates respect dependencies rather than relying on a global numeric **priority** queue.

**Spindle today:** **`TickVariable` / `TickRare` / `TickFixed`** are three **coarse phases**; within each list, callbacks run in **registration (insertion) order**. That matches the book’s preference for **predictable** ordering until a richer **dependency** model exists.

**Future:** optional **priority** or **buckets** require a dedicated spec and **tie-breaking** rules—see [decision_factors.md](../game_manager/decision_factors.md#strict-insertion-order-vs-priority).

### Limitations (as implemented)

- No priorities or ordering beyond **insertion** order per list.
- No unregistration API.
