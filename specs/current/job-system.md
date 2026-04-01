### Specification: job system (as implemented)

**Scope:** `Spindle/src/Spindle/Jobs/JobSystem.h`, `JobSystem.cpp`

---

### Model

- **Workers:** `StartUp(workerCount)` spawns threads; **`workerCount == 0`** is treated as **1**.
- **Queue:** mutex-protected **`DynamicArray<Job>`**; **`KickJob`** pushes; workers and **`Wait`** pop from the **back** (LIFO-style).
- **Jobs:** C-style **`JobEntryPoint`** taking **`std::uintptr_t`**, optional **`JobCounter`** for completion tracking.
- **IDs:** monotonic **`nextId`** for handles; null **`decl.fn`** returns zero id.

---

### `Wait(JobCounter&)`

- Spins while counter **> 0**, attempting **`TryPop`** to execute work on the waiting thread; workers yield when idle; non-workers may **`wait_for`** on the condition variable (1 ms).

---

### Thread-local worker flag

- Implemented as a **file-local** `thread_local bool` in **`JobSystem.cpp`** (not a static data member of **`JobSystem`**) for MSVC DLL compatibility.

---

### Destructor

- Calls **`ShutDown()`** (joins workers, clears queue).

---

### Limitations (as implemented)

- Single global queue; no work-stealing across multiple queues.
- No fibre/coroutine integration.
