Cute Framework (CF for short) is the *cutest* framework available for making 2D and 3D games in C++. CF provides a portable foundational layer for building games in C/C++ without baggage, gnarly dependencies, or cryptic APIs. CF runs almost anywhere, including Windows, MacOS, iOS, Android, Linux, and more!

> [!NOTE]
> Cute Framework documentation covers the C API, however, the vast majority of CF also has associated C++ wrapper APIs that sit along-side the C API in each header.

## Download and Setup

CF must be built from source using Cmake. Cmake provides one of the only reliable ways to setup and build C/C++ programs in a cross-platform manner. If you're new to Cmake there are some step-by-step instructions just below written specifically for getting your project up and running. These steps are a great way to learn about cross-platform developement in general, not just for CF!

### Building from Source

Make sure you have a compiler installed that you're familiar with beforehand. If you're new to C/C++ I highly recommend using Microsoft Visual Studio (Community Edition), for Windows users. If you're MacOS XCode (and command line tools) are recommended. For Linux you'll probably use g++.

1. Download and install CMake (v3.14 or higher, you can just get the latest version). CMake is for easy cross-platform building. Also install [git](https://git-scm.com/downloads). If you're new to git and a Windows user it's highly recommended to use [Github Desktop](https://desktop.github.com/).
2. Copy CMakeLists.txt ([this one here](https://github.com/RandyGaul/cute_framework_project_template/blob/main/CMakeLists.txt)) into the top-level of your project directory.
3. Find + replace "mygame".
4. Make a folder called `src` in the top-level of your project, and place your initial `main.cpp` there.
5. Run CMake on your project folder. If you need help with this step, try reading the [CF + CMake 101 section here](https://github.com/RandyGaul/cute_framework_project_template#cmake-101-walkthrough).

### Building the Framework Itself with Autark

CF itself is built with [Autark](https://autark.dev), a self-contained build system: the vendored `build.sh` bootstraps everything, so no build tool has to be installed -- a C/C++ compiler plus the usual Unix tools (`ar`, `install`, `pkg-config`/`pkgconf`) are enough. The CMake build remains in tree for projects that consume CF with `add_subdirectory()`/`FetchContent`. This Autark build is verified on Linux; macOS support is wired up, while Windows/MSVC, Emscripten, Android and iOS still use CMake.

```sh
./build.sh -J8                      # incremental build of everything
./build.sh -DBUILD_TYPE=Release     # release build (Debug is the default)
./build.sh -DCF_FRAMEWORK_STATIC=0  # shared cute library instead of a static one
./build.sh -l                       # list the available options
```

All artifacts land in `./autark-cache`: `lib/libcute.a` (or `lib/libcute.so`), the tools (`cute-shaderc`, `cute-sym`, `docsparser`), `tests` and every sample next to its data directories.

```sh
./autark-cache/tests                # run all unit tests
./autark-cache/tests test_math      # run selected suites
./build.sh -DCF_RUN_TESTS=1         # build and run the tests
./autark-cache/docsparser .         # regenerate docs/api_reference.md
```

On the first build the pinned third-party sources (SDL3, PhysicsFS, s2n-tls, Box2D, Box3D) are downloaded and built into the cache. Their locations can be overridden, e.g. `./build.sh -DCF_SDL3_URL=<url>`.

Cross targets use a toolchain descriptor and one cache each (`./build.sh --toolchain=toolchains/<target>.autark -H autark-cache/<target>`): `emscripten` builds the samples as web pages (see [Web Builds](topics/emscripten.md)), and `android-arm64-v8a` / `android-x86_64` cross-compile the library with the NDK plus the demo app in `samples/android` (see [Android Builds](topics/android.md)).

| Option | Default | Description |
| --- | --- | --- |
| `CF_FRAMEWORK_STATIC` | `1` | Static `cute` library. `0` builds a shared library. |
| `CF_FRAMEWORK_BUILD_TESTS` | `1` | Build the unit tests. |
| `CF_FRAMEWORK_BUILD_SAMPLES` | `1` | Build the samples. |
| `CF_CUTE_SHADERC` | `1` | Build `cute-shaderc` (on the web: the node build). |
| `CF_CUTE_SYM` | `1` | Build `cute-sym`. |
| `CF_BUILD_DOCSPARSER` | `1` | Build `docsparser`. |
| `CF_RUN_TESTS` | `0` | Build and run the unit tests. |
| `CF_ENABLE_ASAN` / `CF_ENABLE_UBSAN` | `0` | Build with AddressSanitizer / UndefinedBehaviorSanitizer. |
| `CF_USE_SYSTEM_SDL` | `0` | Use an installed SDL3 (3.4.0 or newer, found through its `sdl3` pkg-config module) instead of fetching and building the pinned release. Ignored on Android and the web. |
| `CF_WEBGPU` | `0` | Build the optional WebGPU backend (emdawnwebgpu on the web, a pinned wgpu-native release on desktop). |

### CMake Options

Pass these to CMake with `-D<OPTION>=ON` or `-D<OPTION>=OFF`.

| Option | Default | Description |
| --- | --- | --- |
| `CF_FRAMEWORK_STATIC` | `ON` | Build CF as a static library. `OFF` builds a shared library. |
| `CF_CUTE_SHADERC` | `ON` | Build `cute-shaderc`, the offline shader compiler. See [Shader Compilation](topics/shader_compilation.md). |
| `CF_CUTE_SYM` | `ON` | Build `cute-sym`, the symbol table tool used by the crash reporter. |
| `CF_FRAMEWORK_APPLE_FRAMEWORK` | `OFF` | Build CF as an Apple Framework. |
| `CF_USE_SYSTEM_SDL` | `OFF` | Use an SDL3 you already have installed instead of downloading and building SDL3 from source. |
| `CF_FRAMEWORK_BUILD_TESTS` | `ON` | Build the unit tests (only when CF is the top-level project). |
| `CF_FRAMEWORK_BUILD_SAMPLES` | `ON` | Build the samples (only when CF is the top-level project). |
| `CF_BUILD_DOCSPARSER` | `ON` | Build the documentation generator (only when CF is the top-level project). |

#### Using an Installed SDL3

For the Autark build the same switch is `CF_USE_SYSTEM_SDL=1`: it looks for the `sdl3` pkg-config module (3.4.0 or newer, SDL 4 is rejected), compiles against its headers and links what it reports, and skips fetching SDL3 altogether:

```sh
./build.sh -DCF_USE_SYSTEM_SDL=1
```

The Android and web targets ignore it: Android builds the pinned sources with the NDK for the target API level, and the web uses Emscripten's SDL3 port.

By default CF downloads SDL3 and builds it alongside CF. Set `CF_USE_SYSTEM_SDL=ON` to link against an SDL3 that's already installed, for example from your package manager or your own build. CF finds it with CMake's `find_package(SDL3)`, so point CMake at it with `CMAKE_PREFIX_PATH` (the install prefix) or `SDL3_DIR` (the folder holding `SDL3Config.cmake`) if it isn't in a default location.

```bash
cmake -B build -DCF_USE_SYSTEM_SDL=ON -DCMAKE_PREFIX_PATH=/path/to/sdl3/install
```

- CF needs SDL3 3.4.0 or any newer SDL3 release (SDL 4 is not accepted). Configuration stops with an error listing the versions it found if none fit.
- A static CF build links SDL's static library when the package has one, and otherwise its shared library. A shared CF build links SDL's shared library.
- On Windows, when the SDL3 used is a shared library, CF's own tests and samples get `SDL3.dll` copied next to them. Your own executables need `SDL3.dll` beside them or on `PATH`.
- On Windows, CF reaches into SDL's private D3D12 structs to silence one debug-layer warning. An installed SDL doesn't include the sources CF normally reads those layouts from, so CF uses offsets recorded from SDL 3.4.0. With any other SDL version that warning simply stays on in debug builds.
- The option has no effect on Emscripten, which always uses its own SDL3 port.

## Example Game Window

> Creating a window and closing it.

```cpp
#include <cute.h>
using namespace Cute;

int main(int argc, char* argv[])
{
	// Create a window with a resolution of 640 x 480.
	CF_Result result = make_app("Fancy Window Title", 0, 0, 0, 640, 480, CF_APP_OPTIONS_WINDOW_POS_CENTERED_BIT, argv[0]);
	if (is_error(result)) {
		printf("Error: %s\n", result.details);
		return -1;
	}

	while (app_is_running())
	{
		app_update();
		// All your game logic and updates go here...
		app_draw_onto_screen();
	}

	destroy_app();

	return 0;
}
```
