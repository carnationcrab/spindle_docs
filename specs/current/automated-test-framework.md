### Specification: automated test framework (as implemented)

**Scope:**  
- `Spindle/src/Spindle/Test/SpindleTest.h`  
- `Spindle/src/Spindle/EntryPoint.h` (includes **`Test/*.cpp`**)

---

### Registration

- **`TEST_CASE(FunctionName)`** macro defines a function and a static registrar object that calls **`SpindleTest::TestFramework::registerTest`** with the stringified name.

---

### Execution

- **`RUN_ALL_TESTS()`** sorts tests by category prefix (substring before **`'_'`** in the name) and runs each in order.
- **`RUN_TEST("Name")`** runs a single test.

---

### Assertions

- **`assertTrue` / `assertFalse` / `assertEqual`** (overloads for arithmetic, pointers, strings, generic **`!=`** via **`assertNotEqual`**) — throw **`std::runtime_error`** on failure after logging.
- Helpers **`assertContains`**, **`assertInRange`**, **`assertParenFloats2/3`**, **`assertNull` / `assertNotNull`**.

---

### Logging

- Uses **`SPINDLE_TEST_*`** macros from **`Log.h`**.

---

### Build

- Test sources are **included** into the Sandbox translation unit that pulls **`Spindle.h`** → **`EntryPoint.h`**, not only compiled inside **`Spindle.vcxproj`** (avoid duplicate definitions if both paths are enabled).

---

### Limitations (as implemented)

- No fixture isolation or parallel test execution.
- Category sorting is string-based (comment in **`SpindleTest.h`** acknowledges crudeness).
