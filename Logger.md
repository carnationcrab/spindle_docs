# Spindle Logging System API Documentation

This document provides detailed guidance on how to use the logging system within **Spindle**. The logging system is built upon the **spdlog** library and is designed to help developers monitor, debug, and track events within both Spindle and client applications.

---

## Table of Contents

- [Introduction](#introduction)
- [Getting Started](#getting-started)
  - [Initialization](#initialization)
- [Logging Macros](#logging-macros)
  - [Core Logging Macros](#core-logging-macros)
  - [Client Logging Macros](#client-logging-macros)
- [Log Levels](#log-levels)
- [Usage Examples](#usage-examples)
  - [Basic Logging](#basic-logging)
  - [Formatted Messages](#formatted-messages)
  - [Conditional Logging](#conditional-logging)
- [Advanced Usage](#advanced-usage)
  - [Setting Log Levels](#setting-log-levels)
  - [Custom Loggers](#custom-loggers)
  - [Redirecting Log Output](#redirecting-log-output)
- [Best Practices](#best-practices)
- [Frequently Asked Questions](#frequently-asked-questions)
- [References](#references)

---

## Introduction

The Spindle logging system is a crucial tool for developers to gain insights into the application's behavior. By leveraging the power of **spdlog**, the logging system provides:

- **High Performance**: Efficient logging with minimal overhead.
- **Flexible Formatting**: Supports advanced string formatting.
- **Multiple Log Levels**: Categorize messages by importance.
- **Thread Safety**: Safe logging from multiple threads.

---

## Getting Started

To start using the logging system, you need to initialize it and include the necessary headers in your source files.

### Initialization

Initialize the logging system at the beginning of your application's execution:

```cpp
#include "Spindle/Log.h"

int main(int argc, char** argv) {
    Spindle::Log::Init();

    // Your application code

    return 0;
}
```

**Note**: Failing to initialize the logger before logging messages may result in undefined behavior.

---

## Logging Macros

The logging system provides a set of macros to simplify logging calls. These macros are divided into two categories:

- **Core Logging Macros**: For use within the Spindle codebase.
- **Client Logging Macros**: For use within applications built on top of Spindle.

### Core Logging Macros

Use these macros when logging from within Spindle:

- `SPINDLE_CORE_TRACE(...)`: Trace messages for detailed debugging.
- `SPINDLE_CORE_INFO(...)`: Informational messages.
- `SPINDLE_CORE_WARN(...)`: Warnings about potential issues.
- `SPINDLE_CORE_ERROR(...)`: Error messages indicating a problem.
- `SPINDLE_CORE_FATAL(...)`: Critical errors that may cause shutdown.

### Client Logging Macros

Use these macros when logging from within your application code:

- `SPINDLE_TRACE(...)`: Trace messages.
- `SPINDLE_INFO(...)`: Informational messages.
- `SPINDLE_WARN(...)`: Warnings.
- `SPINDLE_ERROR(...)`: Errors.
- `SPINDLE_FATAL(...)`: Critical errors.

---

## Log Levels

Log levels allow you to control the verbosity of the logging output. The levels, in order of increasing severity, are:

1. **Trace**
2. **Debug**
3. **Info**
4. **Warn**
5. **Error**
6. **Critical**
7. **Off**

**Note**: The `Debug` level is available but not commonly used in this logging system.

---

## Usage Examples

### Basic Logging

#### Spindle Code Example

```cpp
// Inside Spindle source code
SPINDLE_CORE_INFO("Spindle initialized successfully.");
SPINDLE_CORE_WARN("Low memory warning.");
SPINDLE_CORE_ERROR("Renderer failed to initialize.");
```

#### Application Code Example

```cpp
// Inside application code
SPINDLE_INFO("Application started.");
SPINDLE_WARN("Unsupported graphics API selected.");
SPINDLE_ERROR("Failed to load level data.");
```

### Formatted Messages

The logging macros support formatting strings using `{fmt}` syntax:

```cpp
int fps = 60;
SPINDLE_INFO("Current FPS: {}", fps);

std::string playerName = "Player1";
SPINDLE_WARN("Player {} has disconnected.", playerName);
```

### Conditional Logging

Log messages based on conditions:

```cpp
if (!InitializeGraphics()) {
    SPINDLE_CORE_ERROR("Graphics initialization failed.");
}
```

---

## Advanced Usage

### Setting Log Levels

You can adjust the log level to filter out less severe messages:

#### Adjust Core Logger Level

```cpp
// Set core logger to only output warnings and above
Spindle::Log::GetCoreLogger()->set_level(spdlog::level::warn);
```

#### Adjust Client Logger Level

```cpp
// Set client logger to output info messages and above
Spindle::Log::GetClientLogger()->set_level(spdlog::level::info);
```

### Custom Loggers

Create custom loggers for specific modules or systems:

```cpp
auto physicsLogger = spdlog::stdout_color_mt("PHYSICS");
physicsLogger->set_level(spdlog::level::debug);
physicsLogger->info("Physics engine initialized.");
```

### Redirecting Log Output

#### Logging to a File

```cpp
auto fileLogger = spdlog::basic_logger_mt("FILE_LOGGER", "logs/app.log");
fileLogger->set_level(spdlog::level::trace);
fileLogger->info("Logging to a file started.");
```

#### Using Multiple Sinks

Log to both console and file simultaneously:

```cpp
auto consoleSink = std::make_shared<spdlog::sinks::stdout_color_sink_mt>();
auto fileSink = std::make_shared<spdlog::sinks::basic_file_sink_mt>("logs/combined.log", true);

std::vector<spdlog::sink_ptr> sinks { consoleSink, fileSink };
auto combinedLogger = std::make_shared<spdlog::logger>("MULTI_SINK", sinks.begin(), sinks.end());
spdlog::register_logger(combinedLogger);

combinedLogger->set_level(spdlog::level::info);
combinedLogger->info("This message appears in both console and file.");
```

---

## Best Practices

- **Initialize Early**: Call `Spindle::Log::Init()` before any other code to capture all logs.
- **Use Appropriate Log Levels**: Choose the correct log level to prevent log flooding.
- **Avoid Logging in Hot Paths**: Minimize logging in performance-critical code sections.
- **Validate Format Strings**: Ensure the format string matches the provided arguments.
- **Clean Up**: If creating custom loggers, manage their lifecycle appropriately.

---

## Frequently Asked Questions

### Q: What happens if I log before initializing the logger?

**A**: Logging before initialization may lead to null pointer dereferencing since the logger instances are not yet set up. Always initialize the logger first.

### Q: Can I change the log format? TODO: encapsulate this

**A**: Yes. Use `spdlog::set_pattern()` to set a new log pattern:

```cpp
spdlog::set_pattern("%^[%Y-%m-%d %H:%M:%S] [%l] %n: %v%$");
```

### Q: Is the logging system thread-safe?

**A**: Yes. The underlying **spdlog** library is thread-safe, allowing concurrent logging from multiple threads.

### Q: How do I disable logging in release builds?

**A**: Wrap your logging macros with preprocessor directives:

```cpp
#ifdef SPINDLE_DEBUG
    #define SPINDLE_CORE_INFO(...)    ::Spindle::Log::GetCoreLogger()->info(__VA_ARGS__)
#else
    #define SPINDLE_CORE_INFO(...)
#endif
```

---

## References

- **spdlog Library**: [spdlog GitHub Repository](https://github.com/gabime/spdlog)
- **{fmt} Library Syntax**: [fmt Documentation](https://fmt.dev/latest/)

---

Generated instructions