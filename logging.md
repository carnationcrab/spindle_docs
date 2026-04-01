# Integrating Logging into the Engine Using **spdlog**

## Prerequisites

- **Visual Studio 2022** or a compatible IDE with C++ support.
- **Engine Project** and **Sandbox Application** set up.
- Git installed for submodules.

---

## Steps to Implement Logging

### 1. **Add the spdlog Library**

1. **Navigate to the Engine’s Root Directory**.
   - Open the terminal or command prompt in your engine's root directory.

2. **Add spdlog as a Submodule**:
   Run the following command to add **spdlog** to your project:

   ```bash
   git submodule add https://github.com/gabime/spdlog.git Engine/vendor/spdlog
   ```

3. **Initialize and Update Submodule**:
   Ensure you have the library fully fetched by running:

   ```bash
   git submodule update --init --recursive
   ```

### 2. **Include spdlog in the Project**

1. **Add Include Paths**:
   - In **Visual Studio**, right-click on your **Engine** project and select **Properties**.
   - Go to **Configuration Properties > C/C++ > General**.
   - Add the following path to **Additional Include Directories**:

     ```
     $(SolutionDir)Engine\vendor\spdlog\include
     ```

2. **Repeat** the steps above for the **Sandbox** project to ensure **spdlog** is accessible across both projects.

### 3. **Create a Log Wrapper Class**

We will encapsulate **spdlog** within our own `Log` class to simplify its usage and ensure future flexibility.

#### 3.1. **Create the Log Class Header (`Log.h`)**

Create a new header file called `Log.h` in the `Engine/Source/Engine` directory:

```cpp
#pragma once

#include <memory>
#include "spdlog/spdlog.h"
#include "spdlog/fmt/ostr.h"

namespace Engine {

    class Log {
    public:
        static void Init();

        inline static std::shared_ptr<spdlog::logger>& GetCoreLogger() { return s_CoreLogger; }
        inline static std::shared_ptr<spdlog::logger>& GetClientLogger() { return s_ClientLogger; }

    private:
        static std::shared_ptr<spdlog::logger> s_CoreLogger;
        static std::shared_ptr<spdlog::logger> s_ClientLogger;
    };

}

// Core log macros
#define ENGINE_CORE_TRACE(...)    ::Engine::Log::GetCoreLogger()->trace(__VA_ARGS__)
#define ENGINE_CORE_INFO(...)     ::Engine::Log::GetCoreLogger()->info(__VA_ARGS__)
#define ENGINE_CORE_WARN(...)     ::Engine::Log::GetCoreLogger()->warn(__VA_ARGS__)
#define ENGINE_CORE_ERROR(...)    ::Engine::Log::GetCoreLogger()->error(__VA_ARGS__)
#define ENGINE_CORE_FATAL(...)    ::Engine::Log::GetCoreLogger()->critical(__VA_ARGS__)

// Client log macros
#define ENGINE_TRACE(...)         ::Engine::Log::GetClientLogger()->trace(__VA_ARGS__)
#define ENGINE_INFO(...)          ::Engine::Log::GetClientLogger()->info(__VA_ARGS__)
#define ENGINE_WARN(...)          ::Engine::Log::GetClientLogger()->warn(__VA_ARGS__)
#define ENGINE_ERROR(...)         ::Engine::Log::GetClientLogger()->error(__VA_ARGS__)
#define ENGINE_FATAL(...)         ::Engine::Log::GetClientLogger()->critical(__VA_ARGS__)
```

#### 3.2. **Create the Log Class Implementation (`Log.cpp`)**

Create a source file named `Log.cpp` in the `Engine/Source` directory:

```cpp
#include "Log.h"
#include "spdlog/sinks/stdout_color_sinks.h"

namespace Engine {

    std::shared_ptr<spdlog::logger> Log::s_CoreLogger;
    std::shared_ptr<spdlog::logger> Log::s_ClientLogger;

    void Log::Init() {
        spdlog::set_pattern("%^[%T] %n: %v%$");

        s_CoreLogger = spdlog::stdout_color_mt("ENGINE");
        s_CoreLogger->set_level(spdlog::level::trace);

        s_ClientLogger = spdlog::stdout_color_mt("APP");
        s_ClientLogger->set_level(spdlog::level::trace);
    }

}
```

### 4. **Initializing the Logger**

Before using the logging system, it must be initialized. We’ll do this in the main entry point of the engine.

1. **Modify the Entry Point**:
   In the `EntryPoint.h` file, add the logger initialization to the `main` function:

   ```cpp
   #ifdef ENGINE_PLATFORM_WINDOWS

   extern Engine::Application* Engine::CreateApplication();

   int main(int argc, char** argv) {
       Engine::Log::Init();

       ENGINE_CORE_WARN("Initialized Log!");
       ENGINE_INFO("Welcome to the Engine!");

       auto app = Engine::CreateApplication();
       app->Run();
       delete app;
       return 0;
   }

   #endif
   ```

2. **Include the `Log.h` in `Engine.h`**:
   Add this include statement to ensure the logging system is accessible from anywhere in the engine:

   ```cpp
   #include "Engine/Log.h"
   ```

### 5. **Using the Logging System**

Now that logging is set up, you can log messages throughout the **Engine** and **Sandbox** applications using the log macros defined earlier.

#### 5.1. **Core Logging in the Engine**

- Use the **Core Macros** to log messages within the engine:

  ```cpp
  ENGINE_CORE_INFO("Initialized Renderer");
  ENGINE_CORE_ERROR("Failed to load texture");
  ```

#### 5.2. **Client Logging in the Sandbox**

- Use the **Client Macros** in the **Sandbox** project:

  ```cpp
  ENGINE_INFO("Sandbox application started");
  ENGINE_WARN("Low memory warning in Sandbox");
  ```

### 6. **Conclusion**

You’ve now integrated the **spdlog** library into your engine, providing a structured way to log messages from both the engine and client applications. This logging system will be essential for debugging and monitoring the behavior of your engine and applications as they grow.

---

## Reference

This implementation follows the guidelines provided in [Cherno's video on Logging](https://www.youtube.com/watch?v=iqtIKn6I-6I).