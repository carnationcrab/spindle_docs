### Specification: frame profiler (as implemented)

**Scope:** `Spindle/src/Spindle/Profiling/FrameProfiler.h`, `FrameProfiler.cpp`

---

### Behaviour

- **`BeginFrame()`** — clears scope records, resets frame ms, records start time.
- **`Scope(name)`** returns **`ScopeTimer` RAII** — on destruction, records **milliseconds** for that name via **`ProfileScopeRecord`**.
- **`EndFrame()`** — sets total frame time in ms from begin to end.
- **`FrameMilliseconds()`**, **`Scopes()`** accessors.

---

### Export note

- Class and nested **`ScopeTimer`** are **`SPINDLE_API`** for use from the test executable linking the DLL.

---

### Limitations (as implemented)

- No GPU timestamps; CPU-side **`high_resolution_clock`** only.
- No hierarchical tree; flat list of named scopes per frame.
