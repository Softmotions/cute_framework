# AGENTS.md

This document provides essential context for AI assistants (Claude, GPT, Copilot, Cursor, etc.) working with the Cute Framework codebase.

## Project Overview

Cute Framework is a **2D game development framework** written in C/C++ designed to be portable, lightweight, and easy to use. It provides a complete solution for creating 2D games across multiple platforms including Windows, macOS, Linux, iOS, Android, and web browsers (via Emscripten).

**Key Features**:
- Cross-platform support with SDL3 as the platform abstraction layer
- Modern C++20 codebase built with Autark (vendored `build.sh`); the CMake build (4.2+) stays in tree for consumers and the platforms Autark does not cover yet
- Comprehensive graphics pipeline with shader cross-compilation
- Full audio, input, networking, and file system support
- 80 sample programs demonstrating framework capabilities
- Extensive documentation at https://randygaul.github.io/cute_framework/

## Code Style and Conventions

When contributing to Cute Framework, follow these established coding conventions:

### Naming Conventions

**Functions**:
- Public API: `cf_` prefix with snake_case (e.g., `cf_make_app`, `cf_draw_sprite`)
- Internal functions: `s_` prefix for static functions (e.g., `s_init_video`)
- C++ namespace functions: snake_case without prefix (e.g., `sprite_draw`, `app_update`)

**Types and Structures**:
- Structs: `CF_` prefix with PascalCase (e.g., `CF_Sprite`, `CF_Canvas`, `CF_Material`)
- Enums: `CF_` prefix with UPPER_SNAKE_CASE (e.g., `CF_DISPLAY_ORIENTATION_LANDSCAPE`)
- Typedefs: Same as the underlying type convention

**Macros and Constants**:
- Macros: `CF_` prefix with UPPER_SNAKE_CASE (e.g., `CF_INLINE`, `CF_GLOBAL`, `CF_STATIC_ASSERT`)
- Constants: UPPER_SNAKE_CASE or follow enum convention

**Variables**:
- Local variables: snake_case (e.g., `display_id`, `rect`)
- Member variables: snake_case
- Global variables: Typically avoided, but when necessary use descriptive names

### File Organization

**Header Files** (.h):
- Include guards: `CF_[FILENAME]_H` (e.g., `CF_GRAPHICS_H`)
- Copyright notice at the top
- C API wrapped in `extern "C"` for C++ compatibility
- Comprehensive Doxygen-style documentation for public APIs
- Related functions grouped together with `@related` tags
- Many headers define enums via X-macro lists (`CF_*_DEFS`)

**Implementation Files** (.cpp/.c):
- Copyright notice at the top
- System/external includes first, then internal headers
- Static functions and variables at file scope with `s_` prefix
- Logical grouping of related functions

### Documentation Style

**API Documentation**:
```c
/**
 * @function function_name
 * @category category_name
 * @brief    Brief one-line description.
 * @param    param_name    Description of parameter.
 * @return   Description of return value.
 * @remarks  Additional details and usage notes.
 * @related  Related functions for cross-reference.
 */
```

### Code Formatting

**Indentation and Spacing**:
- Use tabs for indentation
- Opening braces on the same line for functions and control structures
- Space after control keywords: `if (`, `while (`, `for (`
- No space after function names: `function_name(`

**Line Length**:
- Generally keep lines under 120 characters
- Break long function signatures across multiple lines if needed

### C++ Specific Conventions

**Namespace**:
- Primary namespace: `Cute` (using `namespace Cute;` in implementation files)
- C++ wrapper functions use snake_case without cf_ prefix

**Modern C++ Features**:
- Target C++20 standard
- Use `CF_INLINE` macro for inline functions (cross-platform compatibility)
- Prefer stack allocation and value semantics where appropriate

### Platform-Specific Code

**Conditional Compilation**:
- Use `#ifdef CF_WINDOWS`, `#ifdef CF_APPLE`, `#ifdef CF_LINUX`, `#ifdef CF_EMSCRIPTEN`
- Platform detection handled in the `# Platform detection.` block near the top of CMakeLists.txt

**Portability Macros**:
- `CF_INLINE` - Platform-appropriate inline keyword
- `CF_GLOBAL` - Global variable declaration
- `CF_STATIC_ASSERT` - Compile-time assertions

### Memory Management

- Prefer stack allocation when possible
- Use `cf_alloc`/`cf_free` for dynamic allocation (not malloc/free)
- RAII patterns in C++ code
- Clear ownership semantics for allocated resources

### Error Handling

- Return `CF_Result` for operations that can fail
- Use `is_error(result)` to check for errors
- Provide meaningful error messages via result system

### Deprecation Pattern

When renaming public API functions:
- The old name remains the real implementation/declaration
- The new name is a `CF_INLINE` forwarding function
- The old name gets `@deprecated` in its doc comment
- C++ wrappers in `namespace Cute` are updated in tandem

## Build System

CF has two build systems in tree and both must be kept working:

- **Autark** (primary for the framework itself): root `Autark` plus component scripts `src/Autark`, `tools/Autark`, `test/Autark`, `samples/Autark` and `deps/*.autark`. Build with the vendored `./build.sh`; artifacts go to `autark-cache/`. Never edit `autark-cache/`.
- **CMake** (kept for consumers and platforms Autark does not cover yet): root `CMakeLists.txt` plus `cmake/`, `tools/CMakeLists.txt`, `test/CMakeLists.txt`, `samples/CMakeLists.txt`.
- **Cross targets** are toolchain descriptors in `toolchains/`: `android-arm64-v8a.autark`, `android-x86_64.autark` (NDK, needs `ANDROID_NDK_HOME`) and `emscripten.autark` (needs an activated emsdk; `./install-emsdk.sh` installs it system-wide). Each target gets its own cache: `./build.sh --toolchain=toolchains/<name>.autark -H autark-cache/<name>`.

When adding or removing a framework source file, update `src/Autark` (C++ and C lists are separate) **and** `CMakeLists.txt` (`CF_SRCS`). New samples need `samples/Autark` (`call { SAMPLE_C|SAMPLE_CXX ... }`, data dirs via `call { SAMPLE_DATA ... }`) **and** `samples/CMakeLists.txt`. New test sources go into `test/Autark` (C and C++ lists) **and** `test/CMakeLists.txt`.

Artifact layout of the Autark build (everything under `autark-cache/`, never edited by hand):

| Path | Contents |
| --- | --- |
| `autark-cache/lib/` | `libcute.a` (or `libcute.so` / `libcute.dylib`), `libcute-box2d.a`, `libcute-box3d.a` |
| `autark-cache/` | tools (`cute-shaderc`, `cute-sym`, `docsparser`, `cute-spirv-tests`, `cute-h264-*`, the fuzzers), `tests`, every sample and its data directories |
| `autark-cache/extern/`, `autark-cache/deps/` | fetched third-party sources and their CMake build trees |
| `autark-cache/include/`, `autark-cache/src/`, `autark-cache/cmake/` | generated `cute_version.h`, `cute_version.cpp`, `cute_crash_slot.c` |

Autark specifics worth knowing:

- Paths: `S{...}` project source, `SS{...}` script source dir, `C{...}` project cache, `CC{...}` unit cache, `%{...}` basename.
- `configure { include/cute_version.h.in }` writes the generated version files into `autark-cache/`, so the source tree stays clean (the CMake build writes them into the tree; both are git-ignored).
- Autark derives exactly one object file per source path, so a source compiled by two rules (e.g. `tools/cute_shader.cpp` in the library and in cute-shaderc) must be staged as a copy into the second rule's cache (`CC{shaderc}`, `test/c`).
- The object-list variable (e.g. `CC_OBJS`) only resolves inside a plain `cc`/`cxx` rule sequence. Inside a macro pass source paths **relative to the script's source directory**: an `S{}` expression as a macro argument yields an empty object list.
- Third-party builds (SDL3, PhysicsFS, s2n-tls) run their own CMake inside tracked `run` rules; Box2D/Box3D sources are compiled directly with `-std=gnu17`.
- `CF_USE_SYSTEM_SDL=1` replaces the fetched SDL3 with an installed one on native targets: `.autark/sdl3_system.sh` validates the `sdl3` pkg-config module (>= 3.4.0, < 4) and publishes its cflags/libs. Android and the web ignore the switch (NDK-built sources and Emscripten's port respectively).
- `CF_WEBGPU=1` compiles the optional WebGPU backend: `deps/wgpu_native.autark` adds `src/cute_graphics_webgpu.cpp` and `imgui_impl_wgpu.cpp` in `src/Autark`, defines `CF_WEBGPU` publicly, and wires `--use-port=emdawnwebgpu` on the web or the pinned wgpu-native release on native targets (`-DIMGUI_IMPL_WEBGPU_BACKEND_DAWN`, linked with an rpath and installed; `.autark/wgpu_native.sh` validates the release or a `CF_WGPU_NATIVE_DIR`).
- Web builds include one tool: `CF_CUTE_SHADERC` also builds `tools/web.autark`, which links the same staged `CC{shaderc}` copies with `-sNODERAWFS=1 -sENVIRONMENT=node` into `autark-cache/web/cute-shaderc.js` (+ `.wasm`, run with `node`). Every other tool stays native, so `tools/Autark` is only included for non-cross builds.
- Samples are a macro list: `call { SAMPLE_C <name> <file.c> }` / `call { SAMPLE_CXX ... }` (C samples link with the C++ driver because the framework carries the C++ runtime), and `call { SAMPLE_DATA <dir> }` copies a data directory into the cache root unconditionally, like the CMake PRE_BUILD copies.
- `crashme` (samples/Autark) is the child process of `test/test_crash.cpp` and must stay in the cache root next to `tests`. It is linked to `CC{crashme}` and then copied + `cute-sym --embed`-ed to `C{crashme}` so the link product stays stable.
- `test/Autark` stages the three C suites under `CC{c}` and compiles them with `-g`; the tests binary gets `tests.sym` beside it (the `cf_symbols(tests FILE)` equivalent).
- `.autark/` holds the upstream check scripts (`system.sh`, `fetch_resource.sh`, ...) next to this
  project's own: `sdl3_system.sh` (the `CF_USE_SYSTEM_SDL` probe), `wgpu_native.sh` (validates a
  wgpu-native release) and `sample_data.sh` (mirrors the sample assets into the cache). Do not modify the
  upstream ones unless a verified bug requires it.
- Autark shell lines are whitespace tokenised: a `^{}` join must be followed by a space before a
  semicolon (`^{X /}; fi` is a syntax error, `^{X /} ; fi` is not), a multi-line
  `shell { }` body joins without separators (write one line, or start every continuation with
  `&&`), and parentheses around `^{}` or macro arguments do not parse.
- `run` rules track only their products, never consumed plain files, so file mirroring cannot be
  a tracked rule: `.autark/sample_data.sh` is a `check` that registers every file with
  `autark dep` and copies only what differs. Checks are cached, so a build with nothing to do runs
  no command at all. Source globs of fetched trees (`deps/box2d.autark`, `deps/box3d.autark`) use
  `@@{ autark glob ... }` for the same reason; a hand added file in a fetched tree needs a clean
  build to be picked up.
- Web: SDL3 comes from Emscripten's `-sUSE_SDL=3` port (nothing is fetched), PhysicsFS builds through `emcmake`, samples link to `<name>.html` with `--preload-file` for their data, and the tools/tests are not built.
- The web target is static only: Emscripten has no link-time shared libraries (a shared wasm module is a side module loaded with `dlopen`), so `CF_FRAMEWORK_STATIC=0` stops the configure with an explanatory error.
- Android: SDL3 builds as a shared `libSDL3.so` (SDL's Java activity loads it by name) and `samples/android/Autark` builds `libmain.so` into `<cache>/android-libs/<abi>/` for the Gradle project in `samples/android` (no `externalNativeBuild`, the APK packages the Autark-built libraries). Android app sources must define `CF_MAIN` so `SDL_main` is exported and link with `-static-libstdc++`. With `-DCF_FRAMEWORK_STATIC=0` the framework is a shared `libcute.so` (SONAME recorded, so `libmain.so` just needs it) that the demo stages beside `libSDL3.so`; such a build needs its own cache and is packaged with `./gradlew assembleDebug -PandroidCache=android-<abi>-shared`.
- The Android descriptors compile against API 33 headers (the crash reporter needs bionic's `execinfo.h`); the APK keeps `minSdk 24`. `cf_fs_init` passes a `PHYSFS_AndroidInit` on Android (PhysicsFS expects JNIEnv + Activity there, not a path).
- `./build.sh -k` writes `autark-cache/compile_commands.json` (it implies a clean rebuild); expose it with a root symlink for clangd.
- After changing anything that feeds the build (option defaults, source lists, flags), rebuild with `./build.sh` and run the affected suites (`./autark-cache/tests <suite>`); a second identical build must compile and link nothing. Build-system edits must keep both builds working (`./build.sh` and `cmake -B build -S .`).

## Build Commands

### Building the Project

Autark (primary; artifacts land in `autark-cache/`):
```bash
./build.sh                       # incremental build of everything (Debug by default)
./build.sh -J8                   # more parallel C/C++ compilation jobs
./build.sh -DBUILD_TYPE=Release  # release build
./build.sh -DCF_FRAMEWORK_STATIC=0
./build.sh -l                    # list options
./build.sh -I --prefix=/tmp/inst # install (cute library + tools)
./build.sh -H /tmp/cache-shared -DCF_FRAMEWORK_STATIC=0   # one cache per configuration
```

Never share one cache (`-H`) between different option sets or targets; each configuration needs its own.

Cross compilation (one cache per target; tests and tools are host-only):
```bash
./build.sh --toolchain=toolchains/android-x86_64.autark -H autark-cache/android-x86_64
./build.sh --toolchain=toolchains/android-arm64-v8a.autark -H autark-cache/android-arm64-v8a
./build.sh --toolchain=toolchains/emscripten.autark -H autark-cache/web
cd samples/android && ./gradlew assembleDebug       # package the demo APK
```

CMake (kept for consumers and the platforms Autark does not cover):
```bash
# Standard build (debug)
cmake -B build/debug -S . -DCMAKE_BUILD_TYPE=Debug
cmake --build build/debug

# Release build
cmake -B build/release -S . -DCMAKE_BUILD_TYPE=Release
cmake --build build/release

# Web build (Emscripten)
emcmake cmake -B build/web -S .
cmake --build build/web

# Build with specific options
cmake -B build -S . \
  -DCF_FRAMEWORK_STATIC=ON \
  -DCF_CUTE_SHADERC=ON
```

### Running Tests
```bash
# Autark: build and run the whole suite (also: ./autark-cache/tests test_math test_mrt)
./build.sh -DCF_RUN_TESTS=1
./autark-cache/tests

# CMake
cmake --build build/debug
./build/debug/tests

# The test executable uses pico_unit framework
# Test files are in test/ directory with pattern test_*.cpp
```

### Building Samples
```bash
# Samples are built with the main project (Autark puts them in autark-cache/)
./autark-cache/[sample_name]
./build/debug/[sample_name]     # CMake build

# Key sample programs (80 available, see samples/Autark):
# Basic: hello_triangle, basic_sprite, basic_input, basic_shapes, basic_camera
# Graphics: basic_instancing, basic_indexed_rendering, stencil_pie_chart, draw_to_texture, compute
# Effects: metaballs, waves, fluid_sim, shallow_water, rainbow_liquid
# Games: spaceshooter, platformer
# ImGui: imgui, imgui_texture
```

## Architecture Overview

### Core Systems

**Graphics Pipeline**:
- SDL_gpu-based renderer (src/cute_graphics_sdlgpu.cpp)
- OpenGL ES 3 renderer for web builds using Emscripten (src/cute_graphics_glad.cpp)
- Runtime shader compilation always available via CF's own shader compiler (libraries/cute/cute_spirv.h)
- cute_spirv emits whatever the active backend consumes: SPIR-V (Vulkan), HLSL compiled by the
  system FXC to DXBC (D3D12), MSL source (Metal), GLSL ES 300 (GLES backend) -- no external
  cross-compilers

**Component Structure**:
- `src/cute_*.cpp` - Core framework components (app, audio, graphics, input, etc.)
- `src/internal/cute_*_internal.h` - Internal implementation headers
- `include/cute_*.h` - Public API headers
- Single header entry point: `include/cute.h`
- `libraries/` - Vendored dependencies (imgui/cimgui, glad, stb, pico, minicoro, single-header cute libs)
- `tools/` - Shader compiler front-end (cute-shader), offline compiler (cute-shaderc), docs_parser

**Rendering Architecture**:
- Mesh system with vertex attributes (CF_MeshInternal)
- Buffer management (vertex, index, instance buffers)
- Canvas-based rendering with default and custom canvases
- Shader uniforms mapped from CF_ShaderInfo types

**ImGui Integration**:
- Wrapper at src/cute_imgui.cpp with internal header cute_imgui_internal.h

### Platform Support

The framework uses SDL3 as the platform abstraction layer and supports:
- Windows (D3D12/Vulkan)
- macOS/iOS (Metal)
- Linux (Vulkan/OpenGL)
- Web (WebGL2/OpenGL ES3 via Emscripten)

Platform detection happens in the `# Platform detection.` block near the top of CMakeLists.txt, with specific build configurations for each target. The Autark build relies on the `SYSTEM_*` variables exported by `.autark/system.sh` and on conditions in the root `Autark` and `deps/*.autark` (s2n-tls and `-lGL` on Linux, frameworks on Darwin, `-msse4.1` on Linux).

### Dependencies

**Vendored** (in libraries/):
- imgui + cimgui (immediate mode GUI)
- glad (OpenGL loader for web builds)
- stb, pico (pico_unit), edubart (minicoro)
- cute/ (single-header cute libs: ckit.h, cute_spirv.h, cute_net.h, cute_sound.h, ...)

**Fetched at build time** (CMake: FetchContent pin in `CMakeLists.txt`; Autark: `.autark/fetch_resource.sh` plus the matching `deps/*.autark`):
- SDL3 3.4.0 (release archive; Emscripten provides its own)
- PhysicsFS (virtual filesystem, pinned commit `9d18d36`)
- s2n-tls v1.6.3 (TLS, Linux only, built against the system libcrypto)
- Box2D v3.1.1 and Box3D v0.1.0 (compiled from the fetched sources, their own CMake builds are skipped)
- Autark overrides the download locations with `CF_SDL3_URL`, `CF_PHYSFS_URL`, `CF_S2N_URL`, `CF_BOX2D_URL`, `CF_BOX3D_URL` (and `CF_S2N_CMAKE_ARGS`)

**Internal Libraries** (in src/internal/):
- yyjson (JSON parsing)
- Various internal headers for subsystems

### Shader System

The framework has a sophisticated shader compilation pipeline:
- Runtime compilation always available; CF ships its own shader compiler (libraries/cute/cute_spirv.h, no external dependencies)
- Front-end library cute-shader (tools/cute_shader.cpp); cute_spirv's transpiler backends emit SPIR-V, HLSL, MSL, and GLSL ES 300
- Offline compiler tool cute-shaderc (tools/cute_shaderc.cpp, CF_CUTE_SHADERC option)
- Builtin shaders in tools/builtin_shaders.h
- Compiler unit tests: cute-spirv-tests (tools/cute_spirv_test.c)

### File Organization

**Directory Structure**:
```
cute_framework/
├── include/              # Public API headers
│   ├── cute.h           # Single header entry point (includes all)
│   └── cute_*.h         # Individual subsystem headers
├── src/                 # Implementation files
│   ├── cute_*.cpp       # Core framework components
│   ├── Autark           # Autark script for the cute library
│   ├── internal/        # Internal implementation headers (+ yyjson)
│   └── data/            # Embedded data (joypad mapping db, fonts)
├── tools/               # cute-shader, cute-shaderc, docs_parser, cute-spirv-tests
│   └── Autark           # Autark script for the standalone tools
├── libraries/           # Vendored dependencies
│   ├── cute/            # Single-header cute libs (ckit.h, cute_spirv.h, ...)
│   ├── imgui/, cimgui/  # Dear ImGui + C bindings
│   └── [glad, stb, pico, ...]
├── deps/                # Autark scripts for the fetched dependencies
│   ├── sdl3.autark      # SDL3 (fetch + its own CMake build)
│   ├── physfs.autark    # PhysicsFS (fetch + its own CMake build)
│   ├── s2n.autark       # s2n-tls (Linux; fetch + its own CMake build)
│   ├── box2d.autark     # Box2D (fetch, compiled directly as C17)
│   └── box3d.autark     # Box3D (fetch, compiled directly as C17)
├── samples/             # 80 example programs (+ Autark script)
│   └── android/         # demo app: Gradle project + demo.c (APK from the Autark cross build)
├── toolchains/          # Autark cross toolchain descriptors (android-arm64-v8a, android-x86_64, emscripten)
├── test/                # Unit tests (53 sources using pico_unit, + Autark script)
├── .autark/             # Upstream Autark check scripts (system.sh, fetch_resource.sh, ...)
├── docs/                # MkDocs documentation source
├── Autark               # Root Autark build script (primary build)
├── build.sh             # Vendored Autark bootstrap (do not edit)
├── install-emsdk.sh     # System-wide Emscripten SDK installer (sudo ./install-emsdk.sh)
├── CMakeLists.txt       # CMake build (consumers, platforms Autark does not cover)
├── PENDING.md           # Known open items that are out of scope for past tasks
├── README.md            # Project overview
└── AGENTS.md            # This file - AI assistant guide
```

**Key Configuration Files**:
- `Autark` - root Autark script: options, compiler/linker flags, version generation, component includes, install rules
- `.autark/system.sh` - toolchain/system detection for the Autark build (exports `CC`, `AR`, `SYSTEM_*`)
- `toolchains/*.autark` - cross toolchain descriptors: `android-arm64-v8a`, `android-x86_64` (NDK, API 33) and `emscripten` (emcc/em++)
- `CMakeLists.txt` - Platform detection (top `# Platform detection.` block) and build options
- `mkdocs.yml` - Documentation site configuration
- `web.cmd` - Emscripten web build helper

### Documentation

**Building Documentation**:
```bash
# Generate docs/api_reference.md and the per-API pages (all generated, git-ignored)
./autark-cache/docsparser .    # Autark build
./build/debug/docsparser .     # CMake build

# Serve documentation locally / build the site
mkdocs serve
mkdocs build
```

The API reference pages are generated into the docs/ directory by the docsparser binary (tools/docs_parser.c) and rendered by mkdocs.
Full documentation is available at https://randygaul.github.io/cute_framework/api_reference/.

### Testing

**Test Infrastructure**:
- Framework: pico_unit (lightweight C++ testing)
- Location: `test/`
- Pattern: `test_*.cpp` files; the three C suites are `test_math.c`, `test_math3d.c` and `test_ckit.c`
- Coverage: Core functionality, math, strings, collections, GPU, audio, video, networking, crash reporting
- Suites are selected by name on the command line; with no arguments every suite runs

```bash
# Autark (tests and crashme both land in autark-cache/)
./build.sh -DCF_RUN_TESTS=1               # build and run everything
./autark-cache/tests                      # run everything
./autark-cache/tests test_math test_mrt   # run selected suites

# CMake
./build/debug/tests
```

Cross builds do not build the test suite (nor the command line tools): run the native suite.

The graphics, audio and video suites need a display/GPU and skip themselves otherwise.
`test_video_record_canvas` is timing sensitive and can fail on a loaded machine.
`test_crash` drives `crashme` as a child process, so that binary must sit next to the test executable.
