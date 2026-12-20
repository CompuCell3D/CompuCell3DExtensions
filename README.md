# CompuCell3DExtensions

Extensions, plugins, and third-party tools that integrate with CompuCell3D.

## Standalone MaBoSS build on Windows

The MaBoSS extension can be configured and built directly with CMake without
running `conda-build`. This is useful for developing and testing the native
extension before packaging it.

The commands below use a Conda environment for Python, CMake, and SWIG, but
the build itself is a normal CMake build. The current Windows development
toolchain is Visual Studio 2019 x64.

### Prerequisites

- Visual Studio 2019 with the C++ workload and Windows SDK.
- A Python environment containing Python, CMake, SWIG, and NumPy.
- The Windows `winflexbison` tools.

The development environment used by the project is:

```powershell
$envPath = "D:\miniforge3\envs\cc3d_compile_2"
```

### Configure and build

Open PowerShell and run:

```powershell
$envPath = "D:\miniforge3\envs\cc3d_compile_2"
$sourcePath = "D:\src\CompuCell3DExtensions"
$buildPath = Join-Path $sourcePath "build\maboss-standalone"
$installPath = Join-Path $buildPath "install"

conda activate $envPath

cmd /c '"C:\Program Files (x86)\Microsoft Visual Studio\2019\Community\VC\Auxiliary\Build\vcvars64.bat" && set' |
    ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            Set-Item -Path "Env:$($matches[1])" -Value $matches[2]
        }
    }

$env:SP_DIR = Join-Path $installPath "Lib\site-packages"

cmake -S (Join-Path $sourcePath "cc3dext\MaBoSS") `
      -B $buildPath `
      -G "Ninja" `
      -DCC3D_EXT_NAME=cc3d `
      "-DPython3_EXECUTABLE=$(Join-Path $envPath 'python.exe')" `
      "-DPython3_INCLUDE_DIR=$(Join-Path $envPath 'include')" `
      "-DPython3_LIBRARY=$(Join-Path $envPath 'libs\python312.lib')" `
      "-DFLEX_EXECUTABLE=$(Join-Path $envPath 'Library\bin\win_flex.exe')" `
      "-DBISON_EXECUTABLE=$(Join-Path $envPath 'Library\bin\win_bison.exe')" `
      -DCMAKE_BUILD_TYPE=Release `
      -DCMAKE_INSTALL_PREFIX=$installPath

cmake --build $buildPath --config Release
cmake --install $buildPath
```

If the Visual Studio environment is already initialized, the `cmd /c` block
can be skipped. The compiler selected by Ninja is the MSVC compiler from the
initialized Visual Studio environment.

### Test the installed extension

```powershell
$env:PYTHONPATH = "$env:SP_DIR;$env:PYTHONPATH"

python -c "from cc3dext import MaBoSSCC3DPy; print(MaBoSSCC3DPy)"
```

This standalone procedure is the native-build baseline. It should be run
before and after the Windows portability work. The Conda recipe build remains
the final packaging and matrix-validation step.

### Run the MaBoSS demo smoke tests

The test suite uses the CC3D MaBoSS cell-cycle demo model while exercising the
native MaBoSS engine directly. Set the demo directory and run it from an
environment containing the built extension:

```powershell
$env:CC3D_MABOSS_DEMO_DIR = "D:\src\conda-build-repos\CompuCell3D\CompuCell3D\core\Demos\MaBoSS\MaBoSSCellCycle\Simulation"
python -m unittest discover -s tests -p "test_*.py" -v
```

The tests verify that the model loads, the configured initial states are
visible, a simulation step advances time, and the engine container can add,
step, and remove an engine cleanly.

## Conda package build

```commandline
cd conda-recipes
conda mambabuild . -c conda-forge --python=3.11
```
