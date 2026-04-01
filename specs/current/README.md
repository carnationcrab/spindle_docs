### Current system specifications (as implemented)

This folder contains **as-is** specification documents: they describe behaviour, files, and dependencies of each Spindle system **as it exists in the repository today**. They are not roadmaps unless a line explicitly says *limitation* or *placeholder*.

**Index**

| Spec | System(s) covered |
|------|---------------------|
| [entry-point-logging-and-build-modes.md](entry-point-logging-and-build-modes.md) | `EntryPoint.h`, `Log`, build modes (`SPINDLE_TEST` vs production) |
| [application-and-client-entry.md](application-and-client-entry.md) | `Application`, `CreateApplication`, Sandbox host |
| [core-settings-and-dll-abi.md](core-settings-and-dll-abi.md) | `Core.h`, `SETTINGS.h`, `SPINDLE_API` |
| [initialiser-and-test-bootstrap.md](initialiser-and-test-bootstrap.md) | `Initialiser`, test-mode bootstrap |
| [subsystem-lifecycle.md](subsystem-lifecycle.md) | `ISubsystem`, `EngineBootstrap`, `ManagerSubsystem`, `JobSystemSubsystem` |
| [manager-singleton.md](manager-singleton.md) | Global `Manager` (`SubsystemManagers/`) |
| [engine-loop-and-frame-context.md](engine-loop-and-frame-context.md) | `EngineLoop`, `FrameContext` |
| [platform-layer.md](platform-layer.md) | `Platform` |
| [update-scheduler.md](update-scheduler.md) | `UpdateScheduler` |
| [time-timers-and-clocks.md](time-timers-and-clocks.md) | `HiResTimer`, `Clocks`, `DtGuards` |
| [job-system.md](job-system.md) | `JobSystem` |
| [frame-profiler.md](frame-profiler.md) | `FrameProfiler` |
| [filesystem-path-sync-directory.md](filesystem-path-sync-directory.md) | `Path`, `FileSystem`, `Directory` |
| [async-io-dispatcher.md](async-io-dispatcher.md) | `AsyncIoDispatcher` |
| [virtual-filesystem-and-file-sources.md](virtual-filesystem-and-file-sources.md) | `VirtualFileSystem`, `IFileSource`, `LooseFileSource`, `ArchiveFileSource` |
| [resources-and-loaders.md](resources-and-loaders.md) | `ResourceManager`, types, handles, `IResourceLoader`, `BinaryBlobLoader` |
| [memory-and-allocators.md](memory-and-allocators.md) | `AlignedAlloc`, `IAllocator`, stack/pool/frame allocators |
| [containers.md](containers.md) | `DynamicArray`, `HashMap`, queues, graphs, etc. |
| [strings-and-utf8.md](strings-and-utf8.md) | `String`, `StringView`, `StringId`, `FixedString`, `Utf8` |
| [configuration-database.md](configuration-database.md) | `ConfigDatabase`, `ConfigTypes` |
| [mathematics-library.md](mathematics-library.md) | `Math/` headers, SIMD helpers |
| [automated-test-framework.md](automated-test-framework.md) | `SpindleTest.h`, test registration, included `Test/*.cpp` |
| [debug-profiling-tools.md](debug-profiling-tools.md) | `StopWatch`, `TimePoint` |

**See also**

- `docs/public/architecture.md` — consolidated architecture (may overlap; prefer this folder for per-system detail).
- `docs/public/specs/README.md` — planned upgrade specifications (future work).
- [`../game_manager/spindle_next_gen_alignment.md`](../game_manager/spindle_next_gen_alignment.md) — next-generation engine direction (streaming proc-gen, async AI, math-heavy; complements loop and resource specs).
- [`gea-third-edition-gap-analysis-and-proposals.md`](gea-third-edition-gap-analysis-and-proposals.md) — chapter-by-chapter gap analysis vs *Game Engine Architecture* (3rd ed.) and proposed upgrades aligned with this codebase.
