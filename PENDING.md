# Still open (outside this task)

- With Clang 19 and `CF_ENABLE_UBSAN=1`, `test_draw_tiled` reports misaligned
  `atlas_cache_internal_texture_t` accesses in `libraries/cute/cute_atlas_cache.h`
  during `test_draw_text_curves`. Reproduced on 243639c7.
- UBSan also reports null member access in `CF_OFFSET_OF` (`include/cute_defines.h`)
  when computing vertex offsets in `s_blit` and `test_uniform_array_vertex_stage`
  on 243639c7.

- Clang 19 reports eight `-Wnull-conversion` warnings in `test/test_app.cpp` and
  `test/test_markups.cpp` where `make_app` receives `NULL` for an integer argument.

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
- Source lists of fetched trees are cached (`@@{ autark glob ... }` in `deps/box2d.autark` and
  `deps/box3d.autark`) so a no-op build stays silent; a file added by hand inside a fetched tree is
  only picked up by a clean build. Only the fetch or the pin (the script itself) invalidates the cache.


