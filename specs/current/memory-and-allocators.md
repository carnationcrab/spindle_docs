### Specification: memory allocation and allocators (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Memory/AlignedAlloc.h` (typically header-only helpers)  
- `Spindle/src/Spindle/Memory/IAllocator.h`  
- `Spindle/src/Spindle/Memory/AllocatorStats.h`  
- `Spindle/src/Spindle/Memory/StackAllocator.h`  
- `Spindle/src/Spindle/Memory/DoubleEndedStackAllocator.h`  
- `Spindle/src/Spindle/Memory/PoolAllocator.h`  
- `Spindle/src/Spindle/Memory/SingleFrameAllocator.h`  
- `Spindle/src/Spindle/Memory/DoubleBufferedAllocator.h`

---

### `AlignedAlloc`

- Used by **`EngineLoop`** to allocate the **per-frame arena** with **`AllocAligned` / `FreeAligned`** (aligned to **64** bytes).

---

### `IAllocator`

- Abstract **`Alloc` / `Free`** with alignment; used by **`DynamicArray`** when an allocator pointer is provided.

---

### Allocator templates (headers)

- **`StackAllocator`**, **`DoubleEndedStackAllocator`**, **`PoolAllocator`**, **`SingleFrameAllocator`**, **`DoubleBufferedAllocator`** — provide region-based allocation patterns for engine and gameplay code (see each header for invariants).

---

### `AllocatorStats`

- Supporting type for tracking allocator statistics (see header).

---

### Usage in engine loop

- **`SingleFrameAllocator`** holds the **1 MiB** frame scratch region; **`BeginFrame()`** resets each frame after **`FrameContext`** is set.

---

### Limitations (as implemented)

- No global replacement of `malloc`; general-purpose heap use remains available via standard library.
