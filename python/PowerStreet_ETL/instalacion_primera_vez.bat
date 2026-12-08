
@echo off
setlocal

set "ROOT=%~dp0"
set "LOG=%ROOT%errores_instalacion.log"
set "PYTHON_VERSION=3.12.9"

> "%LOG%" echo REGISTRO DE INSTALACION - %DATE% %TIME%

echo =================================
echo   CONFIGURACION DEL PROYECTO
echo =================================

echo.
echo Buscando Python %PYTHON_VERSION%...

REM ==========================================
REM 1. LOCALIZAR PYTHON 3.12
REM ==========================================

set "PYTHON_EXE="
set "PY_VERSION="

for /f "delims=" %%P in ('py -3.12 -c "import sys; print(sys.executable)" 2^>>"%LOG%"') do set "PYTHON_EXE=%%P"

if not defined PYTHON_EXE goto PYTHON_MISSING

for /f "delims=" %%V in ('"%PYTHON_EXE%" -c "import sys; print('.'.join(map(str,sys.version_info[:3])))" 2^>>"%LOG%"') do set "PY_VERSION=%%V"

if not "%PY_VERSION%"=="%PYTHON_VERSION%" goto PYTHON_WRONG_VERSION

echo Python encontrado: %PY_VERSION%

>> "%LOG%" echo Python encontrado: %PY_VERSION%
>> "%LOG%" echo Ejecutable: %PYTHON_EXE%

REM ==========================================
REM 2. ELIMINAR ENTORNO ANTERIOR
REM ==========================================

if exist "%ROOT%.venv\" (
    echo.
    echo Eliminando el entorno virtual anterior...

    rmdir /s /q "%ROOT%.venv" >> "%LOG%" 2>&1

    if errorlevel 1 goto DELETE_ERROR
)

REM ==========================================
REM 3. CREAR ENTORNO VIRTUAL
REM ==========================================

echo.
echo Creando entorno virtual con Python %PYTHON_VERSION%...

"%PYTHON_EXE%" -m venv "%ROOT%.venv" >> "%LOG%" 2>&1

if errorlevel 1 goto VENV_ERROR

if not exist "%ROOT%.venv\Scripts\python.exe" goto VENV_NOT_FOUND

REM ==========================================
REM 4. VALIDAR VERSION DEL ENTORNO
REM ==========================================

"%ROOT%.venv\Scripts\python.exe" -c "import sys; sys.exit(0 if sys.version_info[:3] == (3,12,9) else 1)" >> "%LOG%" 2>&1

if errorlevel 1 goto VERSION_ERROR

REM ==========================================
REM 5. ACTIVAR ENTORNO VIRTUAL
REM ==========================================

echo.
echo Activando entorno virtual...

call "%ROOT%.venv\Scripts\activate.bat" >> "%LOG%" 2>&1

if errorlevel 1 goto ACTIVATE_ERROR

echo Entorno virtual listo.

REM ==========================================
REM 6. CONFIGURACION INICIAL
REM ==========================================

echo.
echo Ejecutando configuracion inicial...

pushd "%ROOT%set_up_primera_vez"

if errorlevel 1 goto SETUP_FOLDER_ERROR

python set_up.py >> "%LOG%" 2>&1

set "SETUP_EXIT=%ERRORLEVEL%"

popd

if not "%SETUP_EXIT%"=="0" goto SETUP_ERROR

REM ==========================================
REM 7. FINALIZACION
REM ==========================================

echo.
echo Configuracion completada correctamente.

>> "%LOG%" echo.
>> "%LOG%" echo Configuracion completada correctamente.

pause
endlocal
exit /b 0


REM ==========================================
REM MANEJO DE ERRORES
REM ==========================================

:PYTHON_MISSING
set "ERROR_MSG=PENDEJO, NECESITAS LA VERSION DE PYTHON 3.12.9"
goto FATAL

:PYTHON_WRONG_VERSION
set "ERROR_MSG=PENDEJO, NECESITAS LA VERSION DE PYTHON 3.12.9. VERSION ENCONTRADA: %PY_VERSION%"
goto FATAL

:DELETE_ERROR
set "ERROR_MSG=No se pudo eliminar el entorno virtual anterior."
goto FATAL

:VENV_ERROR
set "ERROR_MSG=Fallo la creacion del entorno virtual."
goto FATAL

:VENV_NOT_FOUND
set "ERROR_MSG=No se encontro Python dentro del entorno virtual."
goto FATAL

:VERSION_ERROR
set "ERROR_MSG=La version de Python del entorno virtual no es la esperada."
goto FATAL

:ACTIVATE_ERROR
set "ERROR_MSG=No se pudo activar el entorno virtual."
goto FATAL

:SETUP_FOLDER_ERROR
set "ERROR_MSG=No se encontro la carpeta set_up_primera_vez."
goto FATAL

:SETUP_ERROR
set "ERROR_MSG=Fallo la configuracion inicial. Codigo de salida: %SETUP_EXIT%"
goto FATAL

:FATAL
echo.
echo =================================
echo ERROR: %ERROR_MSG%
echo =================================
echo.
echo Revisa errores_instalacion.log para conocer los detalles.

>> "%LOG%" echo.
>> "%LOG%" echo ERROR: %ERROR_MSG%
>> "%LOG%" echo Fecha: %DATE% %TIME%

pause
endlocal
exit /b 1

