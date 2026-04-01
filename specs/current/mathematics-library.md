### Specification: mathematics library (as implemented)

**Scope:** `Spindle/src/Spindle/Math/` (headers; largely template/inline)

---

### Layout

- **Core types:** **`Vector`**, **`Point`**, **`Matrix`**, **`Quaternion`**, **`DualQuaternion`**, **`Random`**
- **Geometric primitives:** **`Line`**, **`LineSegment`**, **`Ray`**, **`Plane`**, **`AABB`**, **`Sphere`**, **`OBB`**, **`Frustum`**
- **SIMD helpers:** **`Math/SSE/`**, **`Math/AVX/`** — intrinsics wrappers / algebra helpers (see subfolders)

---

### Documentation depth

- Method-level index and grouping: **`docs/public/mathApi.md`** (maintain alongside this spec).

---

### Testing

- Extensive coverage under **`Spindle/src/Spindle/Test/*Tests.cpp`** (vectors, matrices, primitives, frustum, etc.).

---

### Limitations (as implemented)

- No separate **`SRT.h`** in the current tree (if referenced elsewhere, treat as outdated).
