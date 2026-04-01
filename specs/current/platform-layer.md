### Specification: platform layer (as implemented)

**Scope:** `Spindle/src/Spindle/Engine/Platform.h`, `Platform.cpp`

---

### API

- **`Platform::PumpMessages()`** — static; intended as a **non-blocking** Win32 message pump (`PeekMessage` / `DispatchMessage` per comments).

---

### As implemented

**`PumpMessages()` is a no-op** with a TODO comment: no window class, no `HWND`, no message retrieval. The engine loop still invokes it twice per frame (`Run` loop + `RunOneFrame`).

---

### Intended use (from comments)

- Back the pump with **`PeekMessage` / `DispatchMessage`** when a window layer exists.
- Remains safe to call from tests; currently has no side effects.

---

### Cross-reference

- Planned behaviour is captured in `docs/public/specs/platform-layer-spec.md` (future work).
