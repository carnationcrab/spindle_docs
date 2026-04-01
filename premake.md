# Spindle Engine Development Guide: Project Generation Using Premake

Welcome to the guide for setting up project generation in the **Spindle Engine** using **Premake**. This guide follows along with the steps detailed in the video, covering the setup process, the benefits of using Premake, and how to integrate it into your engine development workflow.

## Table of Contents
1. Introduction to Project Generation
2. Why Use Premake?
3. Setting Up Premake in Spindle
4. Writing the Premake Script
5. Generating Projects
6. Adding a Batch File for Automation
7. Conclusion

---

## 1. Introduction to Project Generation

Project generation allows developers to easily configure and generate project files for different platforms and toolsets. This ensures that the engine can be compiled across various environments (e.g., Windows, Linux, macOS) without manually configuring each build tool. Using Premake makes it simple to generate these project files, maintaining consistency and reducing manual setup time.

---

## 2. Why Use Premake?

Premake is a versatile and easy-to-use tool for project generation, supporting multiple platforms and toolsets, such as Visual Studio, Xcode, and makefiles for Linux.

**Why Premake over alternatives like CMake?**
- **Simplicity**: Premake uses Lua scripting, making it lightweight and intuitive for defining project configurations.
- **Cross-platform**: Easily target different platforms and architectures.
- **Customization**: Define specific build settings, libraries, and configurations.

---

## 3. Setting Up Premake in Spindle

### Step 1: Download and Add Premake to the Project
1. Download **Premake 5** from [Premake's GitHub releases](https://github.com/premake/premake-core/releases).
2. Create a directory called `vendor` inside the **Spindle** project directory.
3. Inside the `vendor` directory, create a folder called `bin` and place the downloaded `premake5.exe` file inside.
4. Download the license file from Premake’s GitHub and place it in the `vendor/premake` directory.

```bash
Spindle/
├── vendor/
│   └── premake/
│       ├── bin/
│       │   └── premake5.exe
│       └── LICENSE
```

### Step 2: Define Premake Script
- Create a new file in the root of the **Spindle** project called `premake5.lua`. This file will define the workspace and project configurations.
- Open `premake5.lua` in your code editor.

---

## 4. Writing the Premake Script

### 4.1. Workspace Definition
The workspace defines the solution for the Spindle engine. The workspace will support 64-bit architecture and include debug, release, and distribution build configurations.

```lua
workspace "Spindle"
    architecture "x64"

    configurations { 
        "Debug", 
        "Release", 
        "Dist" 
    }
```

### 4.2. Project Definition: Spindle
Next, define the project for the Spindle engine, specifying it as a shared library (DLL), and configure it for C++ development.

```lua
project "Spindle"
    location "Spindle"
    kind "SharedLib"
    language "C++"

    targetdir ("bin/" .. outputdir .. "/%{prj.name}")
    objdir ("bin-int/" .. outputdir .. "/%{prj.name}")

    files {
        "%{prj.name}/src/**.h",
        "%{prj.name}/src/**.cpp"
    }

    includedirs {
        "%{prj.name}/vendor/spdlog/include"
    }

    filter "system:windows"
        cppdialect "C++17"
        staticruntime "on"
        systemversion "latest"

        defines {
            "SP_PLATFORM_WINDOWS",
            "SP_BUILD_DLL"
        }

        postbuildcommands {
            ("{COPY} %{cfg.buildtarget.relpath} ../bin/" .. outputdir .. "/Sandbox")
        }

    filter "configurations:Debug"
        defines "SP_DEBUG"
        symbols "On"

    filter "configurations:Release"
        defines "SP_RELEASE"
        optimize "On"

    filter "configurations:Dist"
        defines "SP_DIST"
        optimize "On"
```

### 4.3. Project Definition: Sandbox (Client Application)
The **Sandbox** project will be a console application used to test Spindle.

```lua
project "Sandbox"
    location "Sandbox"
    kind "ConsoleApp"
    language "C++"

    targetdir ("bin/" .. outputdir .. "/%{prj.name}")
    objdir ("bin-int/" .. outputdir .. "/%{prj.name}")

    files {
        "%{prj.name}/src/**.h",
        "%{prj.name}/src/**.cpp"
    }

    includedirs {
        "Spindle/src",
        "Spindle/vendor/spdlog/include"
    }

    links {
        "Spindle"
    }

    filter "system:windows"
        cppdialect "C++17"
        staticruntime "on"
        systemversion "latest"

        defines {
            "SP_PLATFORM_WINDOWS"
        }

    filter "configurations:Debug"
        defines "SP_DEBUG"
        symbols "On"

    filter "configurations:Release"
        defines "SP_RELEASE"
        optimize "On"

    filter "configurations:Dist"
        defines "SP_DIST"
        optimize "On"
```

---

## 5. Generating Projects

After setting up the Premake script, follow these steps to generate Visual Studio projects:

1. Open a command prompt in the **Spindle** directory.
2. Run the following command:

```bash
vendor/premake/bin/premake5.exe vs2019
```

This will generate the Visual Studio 2019 project files for **Spindle** and **Sandbox**.

---

## 6. Adding a Batch File for Automation

To simplify the process of generating project files, create a batch file (`generateProjects.bat`) in the root directory of the **Spindle** project.

```bat
@echo off
vendor/premake/bin/premake5.exe vs2019
pause
```

Now, double-clicking the `generateProjects.bat` file will regenerate all Visual Studio project files without needing to open a command prompt.

---

## 7. Conclusion

You've successfully integrated **Premake** into the **Spindle** engine! With this setup, project files can now be easily generated for multiple platforms and toolsets, streamlining the development process.

You can now expand this Premake script as the engine grows, adding more features and platforms as needed.

---

If you have any questions or run into any issues, feel free to reach out or consult the official [Premake documentation](https://premake.github.io/).