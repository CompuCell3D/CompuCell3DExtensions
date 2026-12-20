set BUILD_CONFIG=Release

mkdir build
cd build

set PYTHON_INCLUDE=%PREFIX%/include
if "%PY_VER%" == "3.15" set PYTHON_INCLUDE=%PREFIX%/include/python

cmake -G "Ninja" ^
      -DCMAKE_BUILD_TYPE:STRING="%BUILD_CONFIG%" ^
      -DCMAKE_PREFIX_PATH="%PREFIX%" ^
      -DCMAKE_INSTALL_PREFIX:PATH="%LIBRARY_PREFIX%" ^
      -DBUILD_SHARED_LIBS:BOOL=ON ^
      -DCC3D_EXT_NAME:STRING=cc3dext ^
      -DPython3_EXECUTABLE=%PYTHON% ^
      -DPython3_INCLUDE_DIR="%PYTHON_INCLUDE%" ^
      -DPython3_LIBRARY="%PREFIX%/libs/python%PY_VER:.=%".lib ^
      -DFLEX_EXECUTABLE="%BUILD_PREFIX%/Library/usr/bin/flex.exe" ^
      -DBISON_EXECUTABLE="%BUILD_PREFIX%/Library/usr/bin/bison.exe" ^
      "%SRC_DIR%/cc3dext/MaBoSS"
if errorlevel 1 exit 1

cmake --build . --config "%BUILD_CONFIG%" --target install
if errorlevel 1 exit 1
