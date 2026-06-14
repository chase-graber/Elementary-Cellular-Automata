@echo off

if "%~1" == "debug" (
    odin build src -out:out/main.exe -debug
    out\main
)

if "%~1" == "run" (
    odin build src -out:out/main.exe
    out\main
) else (
    odin build src -out:out/main.exe
)
