### Specification: containers (as implemented)

**Scope:** `Spindle/src/Spindle/Containers/*.h`

---

### Implemented headers (as present in tree)

| Header | Role |
|--------|------|
| **`DynamicArray.h`** | Resizable array with optional **`IAllocator`**; move-only; no copy. |
| **`Span.h`** | Non-owning view over contiguous elements. |
| **`FixedArray.h`** | Fixed-capacity storage. |
| **`Queue.h`** | Queue abstraction. |
| **`HashMap.h`** | Closed hashing / open addressing; **`DefaultHash`** specialisations; **`find`**, **`insert`**, etc. |
| **`Set.h`** | Set abstraction. |
| **`PriorityQueue.h`** | Priority queue. |
| **`Tree.h`** | Tree structure. |
| **`Graph.h`** | Graph structure. |

---

### Conventions

- Containers are designed to work with **`IAllocator`** where applicable to keep allocation explicit.
- **`HashMap`** includes iteration helpers (e.g. **`ForEach`**) as documented in its header (used for persistence-style overlays in comments).

---

### Coverage

- Not every container has dedicated unit tests; see **`Test/ContainerTests.cpp`** for what is exercised.
