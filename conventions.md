# Spindle Coding Conventions Guide



---

## Table of Contents

- [Introduction](#introduction)
- [General Guidelines](#general-guidelines)
- [Naming Conventions](#naming-conventions)
  - [Namespaces](#namespaces)
  - [Classes and Structs](#classes-and-structs)
  - [Functions and Methods](#functions-and-methods)
  - [Variables](#variables)
  - [Constants and Enumerations](#constants-and-enumerations)
  - [Macros](#macros)
- [Formatting and Style](#formatting-and-style)
  - [Indentation and Braces](#indentation-and-braces)
  - [Line Length](#line-length)
  - [Whitespace](#whitespace)
  - [Comments](#comments)
- [File Organization](#file-organization)
  - [Header Files](#header-files)
  - [Source Files](#source-files)
  - [Include Order](#include-order)
- [Memory Management](#memory-management)
  - [Smart Pointers](#smart-pointers)
  - [Ownership and Responsibility](#ownership-and-responsibility)
- [Error Handling and Assertions](#error-handling-and-assertions)
- [Logging](#logging)
  - [Using the Logging Macros](#using-the-logging-macros)
  - [Log Levels](#log-levels)
- [Macros and Preprocessor Directives](#macros-and-preprocessor-directives)
  - [Macro Usage Guidelines](#macro-usage-guidelines)
  - [Include Guards](#include-guards)
- [Best Practices](#best-practices)
- [References](#references)

---

## Introduction

The coding conventions outlined in this guide are based on the practices established in the Spindle codebase. Consistency in coding style helps new developers get up to speed quickly and makes collaboration smoother. Documentation keeps my brain straight.

**Engine direction (strategic):** Spindle targets modern, data-heavy games (e.g. streamed procedural generation, generative AI dialogue, math-heavy simulation). Architectural intent—thin frame graph, jobs for heavy work, async services for high-latency tasks—is summarised in [`specs/game_manager/spindle_next_gen_alignment.md`](specs/game_manager/spindle_next_gen_alignment.md). That document does not change coding style rules here; it informs **where** long-running work belongs (jobs, pipelines, services) versus the main-thread loop.

---

## General Guidelines

- **Consistency**: Follow the established patterns and styles throughout the codebase.
- **Clarity**: Write code that is easy to read and understand.
- **Simplicity**: Avoid unnecessary complexity; keep code straightforward.
- **Documentation**: Comment code where necessary to explain non-obvious logic or decisions.

---

## Naming Conventions

### Namespaces

- Use the **`Spindle`** namespace for all code within the engine.
- Nested namespaces should be used judiciously to organize code logically.

**Example**:

```cpp
namespace Spindle {
    // Engine code
}
```

### Classes and Structs

- Use **PascalCase** for class and struct names.
- Class names should be nouns that accurately describe the purpose of the class.

**Example**:

```cpp
class LogManager {
    // Class definition
};
```

### Functions and Methods

- Use **camelCase** for function and method names.
- Function names should be verbs or verb phrases that clearly indicate the action performed.

**Example**:

```cpp
void initializeRenderer();
int getFrameRate() const;
```

### Variables

- Use **camelCase** for variable names.
- Variable names should be descriptive and indicate their purpose.
- Member variables should be prefixed with **`m_`** to denote that they are class members.

**Example**:

```cpp
int frameCount;
float deltaTime;
private:
    int m_width;
    int m_height;
```

### Constants and Enumerations

- Use **ALL_CAPS_WITH_UNDERSCORES** for macros and constants.
- Use **PascalCase** for enumeration types and **ALL_CAPS** for enumeration values.

**Example**:

```cpp
const int MAX_BUFFER_SIZE = 1024;

enum class TextureFormat {
    RGBA8,
    RGB8,
    DEPTH24_STENCIL8
};
```

### Macros

- Use **ALL_CAPS_WITH_UNDERSCORES** for macro names.
- Macro names should be prefixed with **`SPINDLE_`** to avoid naming conflicts.

**Example**:

```cpp
#define SPINDLE_DEBUG_MODE
#define SPINDLE_ASSERT(condition, message)
```

---

## Formatting and Style

### Indentation and Braces

- Use **4 spaces** for indentation; do not use tabs.
- Opening braces `{` should be placed on the same line as the control statement or function declaration.
- Closing braces `}` should be aligned with the beginning of the line containing the opening statement.

**Example**:

```cpp
if (condition) {
    // Code block
} else {
    // Code block
}

void someFunction() {
    // Code block
}
```

### Line Length

- Limit lines to a maximum of **120 characters** where possible.
- Break up long lines to improve readability.

### Whitespace

- Use blank lines to separate logical sections of code.
- Add a space after keywords (`if`, `for`, `while`) and between operators.

**Example**:

```cpp
for (int i = 0; i < count; ++i) {
    // Loop body
}

int sum = a + b;
```

### Comments

- Use **`//`** for single-line comments.
- Use **`/* ... */`** for multi-line comments or comment blocks.
- Comment non-obvious code and complex logic.
- For public APIs and complex functions, use **Doxygen-style** comments for documentation.

**Example**:

```cpp
// Update the game state
void update(float deltaTime);

/**
 * Loads a texture from file.
 *
 * @param filePath The path to the texture file.
 * @return True if the texture was loaded successfully.
 */
bool loadTexture(const std::string& filePath);
```

---

## File Organization

### Header Files

- Use the **`.h`** extension for header files.
- Include **`#pragma once`** at the top of every header file to prevent multiple inclusions.
- Header files should contain class declarations, function prototypes, and macro definitions.

**Example**:

```cpp
// Log.h
#pragma once

namespace Spindle {
    class Log {
        // Class declaration
    };
}
```

### Source Files

- Use the **`.cpp`** extension for source files.
- Source files should include their corresponding header file first.

**Example**:

```cpp
// Log.cpp
#include "Log.h"

namespace Spindle {
    // Class implementation
}
```

### Include Order

1. Corresponding header file.
2. Standard library headers.
3. Third-party library headers.
4. Other project headers.

**Example**:

```cpp
#include "Renderer.h"
#include <vector>
#include <memory>
#include "Spindle/Log.h"
#include "Spindle/Platform/Windows/WindowsWindow.h"
```

---

## Memory Management

### Smart Pointers

- Use **smart pointers** (`std::shared_ptr`, `std::unique_ptr`) instead of raw pointers to manage dynamic memory.
- Prefer `std::unique_ptr` when exclusive ownership is required.
- Use `std::shared_ptr` when shared ownership is necessary.

**Example**:

```cpp
std::unique_ptr<Renderer> renderer = std::make_unique<Renderer>();
std::shared_ptr<Texture> texture = std::make_shared<Texture>();
```

### Ownership and Responsibility

- Clearly document and define ownership semantics.
- Avoid unnecessary copying of objects; use references or pointers where appropriate.

---

## Error Handling and Assertions

- Use assertions to validate assumptions during development.
- For recoverable errors, return error codes or use exceptions if appropriate.
- Use the logging system to report errors and warnings.

**Example**:

```cpp
void initialize() {
    SPINDLE_ASSERT(m_renderer != nullptr, "Renderer must be initialized before calling initialize()");
    // Initialization code
}
```

---

## Logging

### Using the Logging Macros

- Use the provided logging macros for consistent logging throughout the codebase.
- Core engine code should use **core logging macros**, prefixed with **`SPINDLE_CORE_`**.
- Application or client code should use **client logging macros**, prefixed with **`SPINDLE_`**.

**Core Logging Macros**:

- `SPINDLE_CORE_TRACE(...)`
- `SPINDLE_CORE_INFO(...)`
- `SPINDLE_CORE_WARN(...)`
- `SPINDLE_CORE_ERROR(...)`
- `SPINDLE_CORE_FATAL(...)`

**Client Logging Macros**:

- `SPINDLE_TRACE(...)`
- `SPINDLE_INFO(...)`
- `SPINDLE_WARN(...)`
- `SPINDLE_ERROR(...)`
- `SPINDLE_FATAL(...)`

**Example**:

```cpp
SPINDLE_CORE_INFO("Renderer initialized successfully.");
SPINDLE_WARN("Texture {} not found.", textureName);
```

### Log Levels

- Use appropriate log levels to categorize messages.
  - **Trace**: Detailed debugging information.
  - **Info**: General information about application flow.
  - **Warn**: Indications of potential issues.
  - **Error**: Errors that prevent normal operation.
  - **Fatal**: Critical errors that require immediate attention.

---

## Macros and Preprocessor Directives

### Macro Usage Guidelines

- Use macros judiciously; prefer inline functions or templates where possible.
- Avoid macros that evaluate arguments multiple times or have side effects.
- Enclose macro arguments and definitions in parentheses to prevent unexpected behavior.

**Example**:

```cpp
#define SPINDLE_MAX(a, b) ((a) > (b) ? (a) : (b))
```

### Include Guards

- Use **`#pragma once`** at the top of header files to prevent multiple inclusions.

**Example**:

```cpp
#pragma once

// Header content
```

---

## Best Practices

- **Initialize Subsystems Early**: Ensure systems like logging are initialized before use.
- **Avoid Global Variables**: Use singleton patterns or dependency injection instead.
- **Minimize Dependencies**: Keep modules decoupled where possible.
- **Write Modular Code**: Break down functionality into reusable components.
- **Document Public APIs**: Provide clear documentation for functions and classes exposed to users.
- **Test Thoroughly**: Write unit tests and perform integration testing to ensure code reliability.

---

## References

- **Spindle Logging System API Documentation**: Detailed guide on using the logging system.
- **C++ Core Guidelines**: [C++ Core Guidelines by Bjarne Stroustrup and Herb Sutter](https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines)
- **spdlog Library**: [spdlog GitHub Repository](https://github.com/gabime/spdlog)
- **{fmt} Library Syntax**: [fmt Documentation](https://fmt.dev/latest/)

---

generated.


FURTHER NOTES

### When adding new dependency

   - must add it to premake file includes for sandbox and spindle

### Alignment and packing

   - remember packing:

   struct InefficientPacking {
    char a;      // 1 byte
    int b;       // 4 bytes
    char c;      // 1 byte
    short d;     // 2 bytes
   }

   - Compiler adds padding here for alignment, resulting in wasted space.

   - add explicit padding to the end to the end of structts

   struct BestPacking {
    U32  mU1;     // 32 bits
    U8   mB3;     // 8 bits
    bool mB5;     // 8 bits
    U8   _pad[2]  // explicit padding
   }
