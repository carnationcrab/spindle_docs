### Specification: high-resolution timer, clocks, and dt guards (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Time/HiResTimer.h`, `HiResTimer.cpp`  
- `Spindle/src/Spindle/Time/Clocks.h`  
- `Spindle/src/Spindle/Time/DtGuards.h`

---

### `HiResTimer`

- Construction stores **`high_resolution_clock::now()`**.
- **`SecondsSinceLastTick()`** returns **`double`** seconds since the previous call and updates the stored time point (first call measures since construction).

---

### `FrameClock`

- **`Tick(dtRealSeconds)`** sets **`deltaSeconds`** and accumulates **`timeSeconds`**.

---

### `TimelineClock`

- Supports **`timeScale`**, **`paused`**, and **`SingleStep`** via **`pendingStepSeconds`**.
- **`Tick(dtRealSeconds)`** order: consume pending step → if paused emit **`deltaSeconds = 0`** → else **`deltaSeconds = dtReal * timeScale`**, advance **`timeSeconds`**.

---

### `DtGuards`

- Fields: **`maxDtRealSeconds`**, **`clampedDtSeconds`**.
- **`Apply(dt)`** — if **`dt > maxDtRealSeconds`**, returns **`clampedDtSeconds`**; otherwise returns **`dt`** (as `double`).

---

### Usage in `EngineLoop`

- Real timeline: **`FrameClock`**.
- Game timeline: **`TimelineClock`** (pause/scale/step).
- **`DtGuards`** clamp **real** dt before clocks tick.
