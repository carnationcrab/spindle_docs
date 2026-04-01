# Engine Setup Guide

This guide provides step-by-step instructions for setting up the **Engine** and **Sandbox** projects in Visual Studio 2022, ensuring they are configured to run together seamlessly.

## Prerequisites

- **Visual Studio 2022** installed with C++ development tools.

## Overview

We will:

- Create a Visual Studio solution containing two projects: **Engine** (a DLL) and **Sandbox** (an executable).
- Configure the projects to link properly.
- Set up an entry point and application class.
- Ensure that **Sandbox** can utilize the **Engine**.

**Engine architecture (background):** high-level direction for streamed content, procedural generation, and async systems is documented in [`specs/game_manager/spindle_next_gen_alignment.md`](specs/game_manager/spindle_next_gen_alignment.md) (not required for IDE setup).

## Steps

### 1. Create the Visual Studio Solution and Projects

1. **Create the Solution and Engine Project**:
   - Open **Visual Studio 2022**.
   - Select **Create a new project**.
   - Choose **Empty Project** under C++ templates.
   - Name the project **Engine**.
   - Check **Place solution and project in the same directory** if you prefer.
   - Set the location to your desired directory (e.g., `C:\Dev\Engine`).
   - Click **Create**.

2. **Configure the Engine Project**:
   - Right-click on the **Engine** project in the **Solution Explorer** and select **Properties**.
   - Under **Configuration Properties > General**:
     - Set the **Configuration Type** to **Dynamic Library (.dll)**.
     - Ensure the **Platform** is set to **x64**. Remove **Win32** (x86) platform support:
       - Go to **Configuration Manager**.
       - Under **Active solution platform**, select **<New...>**.
       - Create a new platform **x64** copying settings from **Win32**.
       - Remove the **Win32** platform.
   - Set the **Output Directory** and **Intermediate Directory**:
     - **Output Directory**: `bin\$(Configuration)-$(Platform)\$(ProjectName)\`
     - **Intermediate Directory**: `bin-int\$(Configuration)-$(Platform)\$(ProjectName)\`
   - Click **OK** to save changes.

3. **Add the Sandbox Project**:
   - Right-click on the **Solution** in the **Solution Explorer** and select **Add > New Project**.
   - Choose **Empty Project** under C++ templates.
   - Name the project **Sandbox**.
   - Ensure it's added to the existing solution.
   - Configure **Sandbox** similarly:
     - Remove **Win32** platform support.
     - Set **Platform** to **x64**.
     - Under **Properties > Configuration Properties > General**:
       - Set **Configuration Type** to **Application (.exe)**.
       - Set **Output Directory** and **Intermediate Directory** to match the **Engine** project.

### 2. Set Up Project Dependencies

1. **Link Sandbox to Engine**:
   - Right-click on the **Sandbox** project and select **Add > Reference**.
   - In the dialog, check the **Engine** project to add it as a reference.
   - This allows **Sandbox** to link against **Engine**.

2. **Configure Include Directories**:
   - For the **Sandbox** project:
     - Right-click on **Sandbox** and select **Properties**.
     - Go to **Configuration Properties > C/C++ > General**.
     - Add the **Engine** project's source directory to **Additional Include Directories**:
       - `$(SolutionDir)Engine\Source\`

### 3. Organize Project Structure

1. **Create Source Directories**:
   - In both **Engine** and **Sandbox** projects, create a folder named **Source**.
   - All source files will reside in these directories.

2. **Set Up Namespaces and Headers**:
   - In the **Engine** project, create a header file `Engine.h` inside the **Source** folder.
   - This header will include all necessary Engine headers for client applications.

### 4. Implement the Engine Application Class

1. **Create the Application Class**:
   - In **Engine's** **Source** directory, create new files for the **Application** class:
     - **Application.h**:
       ```cpp
       #pragma once
       #include "Core.h"

       namespace Engine {
           class ENGINE_API Application {
           public:
               Application();
               virtual ~Application();

               void Run();
           };

           // To be defined in CLIENT
           Application* CreateApplication();
       }
       ```
     - **Application.cpp**:
       ```cpp
       #include "Application.h"

       namespace Engine {
           Application::Application() {}

           Application::~Application() {}

           void Application::Run() {
               while (true) {
                   // Main loop
               }
           }
       }
       ```

2. **Export Symbols for DLL**:
   - Define a macro for DLL export/import.
   - In **Engine**, create a header file **Core.h**:
     ```cpp
     #pragma once

     #ifdef ENGINE_PLATFORM_WINDOWS
         #ifdef ENGINE_BUILD_DLL
             #define ENGINE_API __declspec(dllexport)
         #else
             #define ENGINE_API __declspec(dllimport)
         #endif
     #else
         #error Engine only supports Windows!
     #endif
     ```
   - Use `ENGINE_API` in your class definition in `Application.h`:
     ```cpp
     class ENGINE_API Application {
         // Class definition
     };
     ```

3. **Set Preprocessor Definitions**:
   - For the **Engine** project:
     - Go to **Properties > Configuration Properties > C/C++ > Preprocessor**.
     - Add the following to **Preprocessor Definitions**:
       - `ENGINE_BUILD_DLL; ENGINE_PLATFORM_WINDOWS; %(PreprocessorDefinitions)`
   - For the **Sandbox** project:
     - Add `ENGINE_PLATFORM_WINDOWS; %(PreprocessorDefinitions)`

### 5. Implement the Entry Point

1. **Create the Entry Point Header**:
   - In **Engine**, create a header file **EntryPoint.h**:
     ```cpp
     #pragma once

     #ifdef ENGINE_PLATFORM_WINDOWS

     extern Engine::Application* Engine::CreateApplication();

     int main(int argc, char** argv) {
         auto app = Engine::CreateApplication();
         app->Run();
         delete app;
         return 0;
     }

     #endif
     ```
   - This defines the `main` function and calls `CreateApplication`, which the client application will define.

2. **Include Entry Point in Engine.h**:
   - Update **Engine.h**:
     ```cpp
     #pragma once

     #include "Core.h"
     #include "Application.h"

     // ---Entry Point---------------------
     #include "EntryPoint.h"
     // -----------------------------------
     ```

### 6. Set Up the Sandbox Application

1. **Create Sandbox Application Class**:
   - In **Sandbox's** **Source** directory, create **SandboxApp.cpp**:
     ```cpp
     #include "Engine.h"

     class Sandbox : public Engine::Application {
     public:
         Sandbox() {}
         ~Sandbox() {}
     };

     Engine::Application* Engine::CreateApplication() {
         return new Sandbox();
     }
     ```
   - This defines the client application's implementation and provides `CreateApplication` for the engine to call.

### 7. Build and Run the Application

1. **Build the Engine Project**:
   - Right-click on **Engine** and select **Build**.
   - Ensure it compiles without errors.

2. **Build the Sandbox Project**:
   - Right-click on **Sandbox** and select **Build**.
   - It should link against **Engine** successfully.

3. **Copy the DLL**:
   - After building, copy the `Engine.dll` from the Engine's output directory to the Sandbox's output directory.
   - Alternatively, set up a post-build event to automate this (see below).

4. **Run the Sandbox Application**:
   - Set **Sandbox** as the startup project.
   - Run the application (press **F5**).
   - The application should start and execute the `Run` method from the **Engine**.

### 8. Automate DLL Copying (Optional)

To automate copying the `Engine.dll` after each build:

1. Right-click on **Sandbox** and select **Properties**.
2. Go to **Build Events > Post-Build Event**.
3. In the **Command Line**, add:
   ```bash
   xcopy /Y "$(SolutionDir)bin\$(Configuration)-$(Platform)\Engine\Engine.dll" "$(TargetDir)"
   ```
4. Click **OK** to save the settings.

This command copies the `Engine.dll` to the Sandbox output directory after building.

### 9. Clean Up and Organize Code

- **Exclude Unnecessary Files from Source Control**:
  - Create a `.gitignore` file to exclude files like build directories (`bin`, `bin-int`) and user-specific settings (`*.user`, `.vs/`).

- **Remove Redundant Steps**:
  - Ensure that each step is only mentioned once and in the appropriate section to avoid confusion.

## Conclusion

You have now set up a basic **Engine** and **Sandbox** project structure where the Sandbox application uses the Engine DLL. The Engine controls the application entry point, and the Sandbox defines its specific application behavior. This structure allows for a cleaner and more scalable project architecture.

---

This guide combines all the necessary steps into a single instruction set, removing redundancies and excluding GitHub setup steps as requested.