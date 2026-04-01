### Specification: debug timing tools (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Debug/Tools/TimePoint.h`, `TimePoint.cpp`  
- `Spindle/src/Spindle/Debug/Tools/StopWatch.h`, `StopWatch.cpp`

---

### `TimePoint`

- Represents a time sample (implementation wraps **`std::chrono`** — see source files for exact API).

---

### `StopWatch`

- Implements **`IStopWatch`**; uses **`TimePoint`** for start/stop behaviour (**`Stop()`**).

---

### Relationship to engine profiling

- **`FrameProfiler`** is the **per-frame** engine profiler (see **`frame-profiler.md`**).
- **`StopWatch` / `TimePoint`** are **ad-hoc** debug utilities for local timing.

---

### Compilation

- **`StopWatch.cpp`**, **`TimePoint.cpp`** are part of **`Spindle.vcxproj`**.

---

### Limitations (as implemented)

- Not integrated into **`EngineLoop`** or **`Log`** by default.
