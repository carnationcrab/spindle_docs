### Specification: platform layer (window, messages, timing)

**Status:** draft specification (not implementation-complete)  
**Related:** `Engine/Platform.h`, `Engine/EngineLoop.cpp`, `SETTINGS.h`  
**Strategic alignment:** [game_manager/spindle_next_gen_alignment.md](game_manager/spindle_next_gen_alignment.md) (thin frame graph, observability).

---

### 1. Purpose

Define how Spindle integrates with the **host operating system**: window creation, non-blocking message dispatch, application quit semantics, and coherent coupling with **real time** and **frame timing**. The platform layer isolates Win32 (or future platforms) from gameplay and engine services.

---

### 2. Goals

- **Non-blocking pump:** `Platform::PumpMessages()` (or equivalent) must process pending OS messages without blocking indefinitely in the common case, suitable for a real-time loop.
- **Explicit lifetime:** initialisation and shutdown of OS resources (window, class registration, raw input, etc.) are paired and safe to call from `EngineLoop` or application code exactly once per run.
- **Quit contract:** closing the window or receiving a quit message sets a **queryable flag** consumed by the main loop (`EngineLoop::Run` or equivalent); no hidden `exit()`.
- **Test configuration:** headless or minimal OS integration must be available for automated tests (e.g. no mandatory visible window when `SPINDLE_TEST` or a dedicated flag is set).

### 3. Non-goals

- Full **Raw Input** / gamepad stack (may be specified separately or under Input subsystem).
- Multi-monitor fullscreen management, DPI virtualisation, and drag–drop (future extensions).
- Cross-platform abstraction beyond documenting the **Windows-first** contract in this repository.

---

### 4. Proposed API surface (illustrative)

| Function | Behaviour |
|----------|-----------|
| `Initialise()` | Create window (if applicable), register class, set up timers if needed. |
| `ShutDown()` | Destroy window, unregister where required, clear state. |
| `PumpMessages()` | `PeekMessage` / `DispatchMessage` loop (or platform analogue). |
| `CloseRequested()` | True after user/system requests exit. |

Names may match existing code; this spec fixes **semantics**, not identifiers.

---

### 5. DLL and module identity (Windows)

When the engine runs inside a **DLL** loaded by an executable, window class registration must use the **correct `HINSTANCE`** for the module that contains `WndProc` (not necessarily the host exe). The implementation must document whether `GetModuleHandleEx` or `DllMain`-stored instance is used.

---

### 6. Interaction with `EngineLoop`

- `Run()` must combine **OS quit** with **engine quit** (`RequestQuit()`).
- `RunOneFrame()` may call the pump once per frame; document double-pump if both `Run` and `RunOneFrame` are used in tests.

---

### 7. Acceptance criteria

- [ ] Platform initialisation and shutdown are symmetrical and safe if `Run()` exits early.
- [ ] Closing the host window ends the main loop without leaking GDI/user handles (verified under a debug tool on Windows).
- [ ] Test builds can run without requiring interactive window focus (documented flag or `SPINDLE_TEST` behaviour).
- [ ] This document’s API semantics are reflected in `docs/public/engineLoop.md` or `architecture.md`.

---

### 8. References

- Gregory, *Game Engine Architecture* (3rd ed.), game loop and platform integration.
- `docs/public/engineLoop.md`
