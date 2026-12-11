<p align="center">
<img src=https://github.com/RandyGaul/cute_framework/blob/master/assets/CF_Banner_Hifi_1280.png>
<br>
<br>
<img alt="GitHub Workflow Status" src="https://img.shields.io/github/actions/workflow/status/randygaul/cute_framework/build.yml">
<img alt="Discord" src="https://img.shields.io/discord/432009046833233930?label=discord">
</p>

[Cute Framework](https://randygaul.github.io/cute_framework/) (CF) is the *cutest* framework available for making 2D and 3D games in C++. It provides a portable foundational layer for building games in C/C++ without baggage, gnarly dependencies, or cryptic APIs. CF runs almost anywhere, including Windows, MacOS, iOS, Android, Linux, Browsers, and more!

<p align="center"><img src="assets/block_man.gif"></p>


## Download and Setup

Cute Framework is designed to be built from source. You can link your project against CF as either a static or shared library. Be sure to visit the [Cute Framework documentation site](https://randygaul.github.io/cute_framework/) for more in-depth details and steps.

## Example Game Window

> Creating a window and closing it.

```cpp
#include <cute.h>
using namespace Cute;

int main(int argc, char* argv[])
{
	// Create a window with a resolution of 640 x 480.
	CF_Result result = make_app("Fancy Window Title", 0, 0, 0, 640, 480, CF_APP_OPTIONS_WINDOW_POS_CENTERED_BIT, argv[0]);
	if (is_error(result)) return -1;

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

### Building from Source

Building CF should be done with CMake. The reason CMake is chosen, is it's one of the only working cross-platform build generators in existence, that actually works pretty much everywhere. Make sure you have a compiler installed that you're familiar with beforehand. If you're new to C/C++ I highly recommend using Microsoft Visual Studio (Community Edition), for Windows users. If you don't like Visual Studio you can try gcc/g++ (MinGW), [tdm-gcc](https://jmeubank.github.io/tdm-gcc/) is recommended in this case. Alternatively if you're on an older OS such as Windows 8, you can use [w64devkit](https://github.com/skeeto/w64devkit) which should also work. If you're MacOS, XCode (and the command line tools) are recommended. For Linux you'll probably use g++.

It's highly recommended to use CF's [Cmake project template](https://github.com/RandyGaul/cute_framework_project_template#cmake-101-walkthrough) and follow along these steps with it!

1. Download and install CMake (v3.14 or higher, you can just get the latest version). CMake is for easy cross-platform building. Also install [git](https://git-scm.com/downloads). If you're new to git and a Windows user it's highly recommended to use [GitHub Desktop](https://desktop.github.com/).
2. Copy CMakeLists.txt ([this one here](https://github.com/RandyGaul/cute_framework_project_template/blob/main/CMakeLists.txt)) into the top-level of your project directory.
3. Find + replace "mygame" to your game name (no underscores, spaces, or special characters allowed).
4. Make a folder called `src` in the top-level of your project, and place your initial `main.cpp` there.
5. Run CMake on your project folder. If you need help with this step, try reading a setup guide for CF here: [CF - CMake 101](https://github.com/RandyGaul/cute_framework_project_template#cmake-101-walkthrough).

> **Note** For Linux users make sure to you have Vulkan, gcc/g++, etc. installed and setup. You can try these commands:
```cpp
sudo apt-get update -qq
sudo apt-get install build-essential gcc-multilib cmake
sudo apt-get install libasound2-dev libpulse-dev
sudo apt-get install -y --no-install-recommends libvulkan-dev libx11-dev libxcursor-dev libxrandr-dev libxinerama-dev libxi-dev libxext-dev libxfixes-dev
```
> **Note** On WSL2 you may also need `sudo apt install libpulse0`.

#### Building the framework itself

CF itself builds with [Autark](https://autark.dev) through the vendored `build.sh` -- no build tool to install beyond the usual Unix prerequisites (a C/C++ compiler, `ar`, `install` and `pkg-config`/`pkgconf`) and CMake is not needed. The Autark build is verified on Linux; macOS support is wired up, while Windows/MSVC, Emscripten, Android and iOS still build with CMake. All artifacts -- the `cute` library, the command line tools, the unit tests and every sample -- land in `./autark-cache`.

```sh
./build.sh -J8                      # incremental build of everything
./build.sh -DBUILD_TYPE=Release     # release build
./build.sh -DCF_FRAMEWORK_STATIC=0  # shared cute library instead of a static one
./build.sh -DCF_USE_SYSTEM_SDL=1    # use an installed SDL3 instead of building it
./build.sh -l                       # list the available options

./autark-cache/tests                # run all unit tests
./build.sh -DCF_RUN_TESTS=1         # build and run the unit tests
./autark-cache/hello_triangle       # run a sample
```

SDL3 (unless `CF_USE_SYSTEM_SDL=1` uses an installed one), PhysicsFS, s2n-tls, Box2D and Box3D are downloaded and built automatically on the first build (pinned versions, see the `deps/*.autark` scripts). The CMake build stays in tree and keeps working unchanged for projects that consume CF through `add_subdirectory()`/`FetchContent`, and for the platforms the Autark build does not cover yet.

Cross compilation uses a toolchain descriptor and one cache per target:

```sh
# Web (Emscripten): install the SDK once, then build the samples as .html pages
sudo ./install-emsdk.sh
./build.sh --toolchain=toolchains/emscripten.autark -H autark-cache/web

# Android (NDK; ANDROID_NDK_HOME must be set), plus the demo APK on an emulator
./build.sh --toolchain=toolchains/android-x86_64.autark -H autark-cache/android-x86_64
./build.sh --toolchain=toolchains/android-arm64-v8a.autark -H autark-cache/android-arm64-v8a
cd samples/android && ./gradlew assembleDebug
```

# Resources

The [documentation website](https://randygaul.github.io/cute_framework/) is the go-to place for finding all the resources available. Here are some quick-links to get you started:

- [Topics and Tutorials](https://randygaul.github.io/cute_framework/topics/)
- [Samples](https://github.com/RandyGaul/cute_framework/tree/master/samples)
- [Made with Cute Famework](https://github.com/RandyGaul/cute_framework/blob/master/docs/made_with_cf.md)
- [API Reference](https://randygaul.github.io/cute_framework/api_reference)

If you're stuck and need help then check out the [Discord chat](https://discord.gg/2DFHRmX). Feel free to pop in and ask questions, make suggestions, or have a discussion. General gamedev chatting unrelated to CF is also welcome!

Feel free to open up an [issue right here on GitHub](https://github.com/RandyGaul/cute_framework/issues) to ask any questions. If you'd like to make a pull request I highly recommend opening a GitHub issue first to start a discussion on any changes you would like to make.

# Contributing

The main ways to contribute to CF are:

- Bug reporting/fixes
- Adding new sample code
- Editing the docs

Read on below for instructions on each style of contribution. If you wish to add in new features to CF please open a GitHub issue to discuss the proposal first, to avoid putting in effort on a PR before receiving any feedback and avoid wasted work.

## Bug Reporting/Fixes

Simply open up a GitHub issue for reporting bugs. Be sure to describe as much detail as you can to understand or debug the problem.

For bug fixes please create a GitHub pull request. Try to be careful to match CF code style, and describe your decision making and the problem involved.

## Adding new Sample Code

The CF [samples](https://github.com/RandyGaul/cute_framework/tree/master/samples) are quite easy to extend. Simply copy + paste one of the other samples to get started, such as one of the simpler ones, perhaps [basic_sprite](https://github.com/RandyGaul/cute_framework/blob/master/samples/basic_sprite.cppb). or [basic_input.c](https://github.com/RandyGaul/cute_framework/blob/master/samples/basic_input.c).

Hook up the sample to both build systems. For Autark add a `call` to [samples/Autark](https://github.com/RandyGaul/cute_framework/blob/master/samples/Autark) -- `SAMPLE_C` for .c files, `SAMPLE_CXX` for .cpp files:

```
call { SAMPLE_CXX waves waves.cpp }
call { SAMPLE_CXX shallow_water shallow_water.cpp }
call { SAMPLE_C   noise noise.c }
call { SAMPLE_C   new_sample new_sample.c }
```

For CMake add it to the [CmakeLists.txt file](https://github.com/RandyGaul/cute_framework/blob/master/samples/CMakeLists.txt) the same way:

```cmake
...
add_sample(waves waves.cpp)
add_sample(shallow_water shallow_water.cpp)
add_sample(noise noise.c)
add_sample(new_sample new_sample.c)
```

If your sample needs access to files on disk, such as assets like images or audio, create a folder in CF's samples folder. Name it "new_sample_data", where "new_sample" is the name of your new sample. Then tell both builds to copy the assets next to the executables: `call { SAMPLE_DATA new_sample_data }` in [samples/Autark](https://github.com/RandyGaul/cute_framework/blob/master/samples/Autark), and an `add_custom_command(TARGET new_sample PRE_BUILD ...)` line in [CmakeLists.txt](https://github.com/RandyGaul/cute_framework/blob/master/samples/CMakeLists.txt).

```cmake
	add_custom_command(TARGET spaceshooter PRE_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/spaceshooter_data $<TARGET_FILE_DIR:spaceshooter>/spaceshooter_data)
	add_custom_command(TARGET waves PRE_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/waves_data $<TARGET_FILE_DIR:waves>/waves_data)
	add_custom_command(TARGET shallow_water PRE_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/shallow_water_data $<TARGET_FILE_DIR:shallow_water>/shallow_water_data)
	add_custom_command(TARGET shallow_water PRE_BUILD COMMAND ${CMAKE_COMMAND} -E copy_directory ${CMAKE_SOURCE_DIR}/new_sample $<TARGET_FILE_DIR:shallow_water>/new_sample)
```

And that's it! Regenerate your project and you will be able to build your new sample. Once confirmed working as intended, open a pull request to add in your new sample!

## Editing the Docs

All of CF's docs for the [CF website](https://randygaul.github.io/cute_framework/) are located here in GitHub [under the docs folder](https://github.com/RandyGaul/cute_framework/tree/master/docs). Editing any of these docs is a good way to contribute to CF through a pull-request.

Please note that the reference pages for functions/structs are automatically generated by CF's [docs parser + generator](https://github.com/RandyGaul/cute_framework/blob/master/tools/docs_parser.c). You can run this executable to regenerate all of the docs files for all of CF. If you wish to edit any of the reference pages be sure to edit the appropriate file in CF's actual source code and regenerate the docs by running [docs_parser](https://github.com/RandyGaul/cute_framework/blob/master/tools/docs_parser.c).

CF uses [MkDocs](https://www.mkdocs.org/) with the [Material theme](https://squidfunk.github.io/mkdocs-material/) to generate the website, so you can run `mkdocs serve` to preview the docs locally. 

MkDocs requirements:

```
pip install mkdocs mkdocs-material "mkdocs-material[imaging]" markdown-callouts
```

<p align="center"><img src=https://github.com/RandyGaul/cute_framework/blob/master/assets/CF_Logo_Pixel_2x.png></p>

