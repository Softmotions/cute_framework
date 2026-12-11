# Still open (outside this task)

- The web WebGPU smoke *page* is built (`autark-cache/web-gpu/web_smoke.html`), but its runner
  `tools/web_smoke.py` (headless Chrome, one pass with WebGPU and one with WebGPU disabled to
  check the WebGL 2 fallback) is not wired into Autark, and no browser is installed on the build
  host, so the page was never loaded. The CMake CI still owns that check.
- Native `CF_WEBGPU` covers Linux and macOS only: the pinned wgpu-native table has no Windows
  entry and the DLL/import-library handling for it is unwritten, because Autark has no Windows
  toolchain to validate it with. Windows users stay on the CMake build.
- `CF_FRAMEWORK_STATIC=0` works natively and on Android, but not on the web: Emscripten has no
  link-time shared libraries (a "shared" wasm module is a side module the app must load with
  `dlopen`), so the web target stops with an explanatory error and always ships the static library.
  Supporting it would need dlopen-based indirection for CF's whole public API.
- The crash reporter needs bionic's `execinfo.h` (API 33+), so the Android toolchain compiles
  against API 33 headers while the APK declares `minSdk 24`; on older devices reports carry no
  frames. A graceful fallback belongs in `libraries/cute/cute_crash.h`.
- Android is validated on the x86_64 emulator (Vulkan, rendering, input surface); arm64-v8a is
  cross-built and packaged but was not run on a device. The demo APK has no assets and does not
  exercise audio, networking or the crash reporter upload path.
- `install-emsdk.sh` was written for a system-wide (sudo) install, but the web build was validated
  with an emsdk in a temp dir, so the sudo path itself is untested.
- Install rules install the cute library and the tools only; public headers and a pkg-config file
  are not installed (the CMake install installs the target only as well).
- Sample data directories are copied by an unconditional rule (mirroring the CMake PRE_BUILD
  copy_directory step); per-file change tracking inside a data directory is not modelled.
- `samples/basic_ecs.cpp` is in neither sample list, and cannot be: it is stale against the ECS
  API (`CF_ComponentList` and the old `CF_GET_COMPONENTS` form are gone), so it does not compile.
  Listing it needs the sample rewritten against the current `cf_ecs` API first.
- `CF_FRAMEWORK_APPLE_FRAMEWORK` (Apple framework output) is not implemented in Autark.

