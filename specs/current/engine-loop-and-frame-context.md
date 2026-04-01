### Specification: engine loop and frame context (as implemented)

**Scope:** `Spindle/src/Spindle/Engine/EngineLoop.h`, `EngineLoop.cpp`, `Spindle/src/Spindle/Engine/FrameContext.h`

---

### `EngineLoop` ownership

On construction:

1. **`ResourceManager`** is bound to an internal **`VirtualFileSystem`**.
2. **`LooseFileSource`** rooted at **`"."`** is mounted at priority **100**.
3. **`BinaryBlobLoader`** is registered with the resource manager.
4. A **1 MiB**, **64-byte** aligned block is allocated; **`SingleFrameAllocator`** is initialised over it.
5. **`frame.fixedDt`** defaults to **1/60** seconds.

On destruction:

1. **`ShutDownAllSubsystems()`** runs (reverse shut-down via bootstrap).
2. Frame arena is **`FreeAligned`**.

---

### Subsystem start-up (production)

**`StartUpAllSubsystems()`** registers **`ManagerSubsystem`** then **`JobSystemSubsystem`** and calls **`EngineBootstrap::StartUpAll()`**. Failure sets **`quitRequested`** and unwinds.

---

### `Run()`

1. Start subsystems.
2. Loop while **`!quitRequested`**: **`Platform::PumpMessages()`**, **`RunOneFrame()`**.
3. Shut down subsystems.

---

### `RunOneFrame()` (exact order)

1. **`FrameProfiler::BeginFrame()`**
2. **`Platform::PumpMessages()`**
3. **`HiResTimer::SecondsSinceLastTick()`** → `dtReal`
4. **`DtGuards::Apply(dtReal)`**
5. **`FrameClock::Tick`**, **`TimelineClock::Tick`** — fill **`FrameContext`** (`dtReal`, `dtGame`, `timeReal`, `timeGame`)
6. Set **`frame.frameAllocator`**, **`frame.jobs`**, **`frame.resources`**
7. **`SingleFrameAllocator::BeginFrame()`**
8. **`UpdateScheduler::TickVariable`**
9. **`UpdateScheduler::TickRare`**
10. Fixed step: accumulate **`dtGame`**; while **`accumulator >= fixedDt`**, **`TickFixed`**
11. **`interpolationAlpha`** = remainder / `fixedDt`
12. Profiler scope for renderer stub (no GPU work)
13. **`ResourceManager::TickStreaming()`** (placeholder body)
14. **`FrameProfiler::EndFrame()`**; **`frame.frameIndex++`**

---

### `FrameContext`

Exposes per-frame timing, **`fixedDt`**, **`interpolationAlpha`**, and pointers to **`SingleFrameAllocator`**, **`JobSystem`**, **`ResourceManager`**.

---

### Public controls

- **`RequestQuit()`** / **`QuitRequested()`**
- **`SetPaused`**, **`SetTimeScale`**, **`SingleStep`** on **`TimelineClock`**
- **`Scheduler()`** returns **`UpdateScheduler&`**

---

### Limitations (as implemented)

- No **`Manager::tick`** call inside the loop (global manager is only started/stopped via subsystem).
- Renderer scope is empty; no swap chain or GPU API.
