@echo off
setlocal enabledelayedexpansion

echo ========================================
echo    Storage Info Plugin - Test Runner
echo ========================================
echo.

set FAILED=0

:: Install Dependencies
echo.
echo [1/6] Installing Dependencies...
echo =====================================
flutter pub get
if errorlevel 1 (
    echo [FAILED] Dependencies installation
    set /a FAILED+=1
) else (
    echo [PASSED] Dependencies installation
)

:: Analyze Code
echo.
echo [2/6] Analyzing Code...
echo =====================================
flutter analyze
if errorlevel 1 (
    echo [FAILED] Code analysis
    set /a FAILED+=1
) else (
    echo [PASSED] Code analysis
)

:: Format Check
echo.
echo [3/6] Checking Code Format...
echo =====================================
dart format --set-exit-if-changed .
if errorlevel 1 (
    echo [FAILED] Code format
    set /a FAILED+=1
) else (
    echo [PASSED] Code format
)

:: Unit Tests
echo.
echo [4/6] Running Unit Tests...
echo =====================================
flutter test
if errorlevel 1 (
    echo [FAILED] Unit tests
    set /a FAILED+=1
) else (
    echo [PASSED] Unit tests
)

:: Unit Tests with Coverage
echo.
echo [5/6] Running Unit Tests with Coverage...
echo =====================================
flutter test --coverage
if errorlevel 1 (
    echo [FAILED] Unit tests with coverage
    set /a FAILED+=1
) else (
    echo [PASSED] Unit tests with coverage
    if exist coverage\lcov.info (
        echo Coverage report generated: coverage\lcov.info
    )
)

:: Check for devices
echo.
echo [6/6] Checking for Connected Devices...
echo =====================================
flutter devices > devices.txt 2>&1
findstr /C:"No devices detected" devices.txt >nul
if !errorlevel! equ 0 (
    echo No devices detected. Skipping integration tests.
    echo Connect a device or start an emulator to run integration tests.
    del devices.txt
) else (
    echo Device(s) detected
    type devices.txt
    del devices.txt

    echo.
    echo Running Integration Tests...
    echo =====================================
    cd example
    flutter pub get
    flutter test integration_test\storage_info_integration_test.dart
    if errorlevel 1 (
        echo [FAILED] Integration tests
        set /a FAILED+=1
    ) else (
        echo [PASSED] Integration tests
    )
    cd ..
)

:: Summary
echo.
echo ========================================
echo            Test Summary
echo ========================================
echo.

if !FAILED! equ 0 (
    echo [SUCCESS] All tests passed successfully!
    echo.
    echo You're ready to commit!
    exit /b 0
) else (
    echo [ERROR] !FAILED! test(s) failed
    echo.
    echo Please fix the failing tests before committing.
    exit /b 1
)
