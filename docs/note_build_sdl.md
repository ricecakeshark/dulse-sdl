# note to build SDL3 and SDL3_~~~

## Windows

### probably need to install

* MSVC v143 – VS 2022 C++ x64/x86 build tool
* Windows 11 SDK
* C++ CMake tools for Windows

### build SDL3

run:
```sh
cmake -S . -B build
cmake --build build --config Release
```

### build SDL3_ttf

execute external/download.sh or external/Get-GitModules.ps1
```sh
cmake -S . -B build -DSDL3_DIR="path/to/SDL3"
cmake --build build --config Release
```
replace "path/to/SDL3" to actual directory path.

### build SDL3_image

execute external/download.sh or external/Get-GitModules.ps1
```sh
cmake -S . -B build -DSDL3_DIR="path/to/SDL3"
cmake --build build --config Release
```