@echo off
REM ==============================================================================
REM Git Hooks Installation Script for Windows
REM ==============================================================================
REM Installs and configures the Git Flow enforcement hook suite on Windows.
REM This script calls the bash installation script using Git Bash.
REM
REM Features:
REM - Detects Git Bash installation
REM - Executes install-hooks.sh with proper environment
REM - Handles Windows-specific path conversions
REM - Provides fallback instructions
REM
REM Usage:
REM   install-hooks.bat
REM
REM Author: Enterprise Development Team
REM ==============================================================================

setlocal enabledelayedexpansion

REM Colors for Windows (limited support)
set "GREEN=[92m"
set "RED=[91m"
set "YELLOW=[93m"
set "CYAN=[96m"
set "RESET=[0m"

echo.
echo %CYAN%========================================%RESET%
echo %CYAN%  Git Hooks Installation (Windows)%RESET%
echo %CYAN%========================================%RESET%
echo.

REM ==============================================================================
REM Verify we're in a Git repository
REM ==============================================================================

git rev-parse --git-dir >nul 2>&1
if errorlevel 1 (
    echo %RED%ERROR: Not a Git repository!%RESET%
    echo.
    echo Please run this script from within a Git repository.
    echo.
    pause
    exit /b 1
)

echo %GREEN%[OK]%RESET% Git repository detected
echo.

REM ==============================================================================
REM Find Git Bash
REM ==============================================================================

echo Searching for Git Bash...
echo.

set "BASH_PATH="

REM Check common Git Bash locations
set "GIT_PATHS[0]=C:\Program Files\Git\bin\bash.exe"
set "GIT_PATHS[1]=C:\Program Files (x86)\Git\bin\bash.exe"
set "GIT_PATHS[2]=C:\Git\bin\bash.exe"
set "GIT_PATHS[3]=%PROGRAMFILES%\Git\bin\bash.exe"
set "GIT_PATHS[4]=%PROGRAMFILES(X86)%\Git\bin\bash.exe"
set "GIT_PATHS[5]=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"

for /l %%i in (0,1,5) do (
    if exist "!GIT_PATHS[%%i]!" (
        set "BASH_PATH=!GIT_PATHS[%%i]!"
        goto :bash_found
    )
)

REM Try to find bash in PATH
where bash.exe >nul 2>&1
if not errorlevel 1 (
    for /f "tokens=*" %%a in ('where bash.exe') do (
        set "BASH_PATH=%%a"
        goto :bash_found
    )
)

REM Git Bash not found
echo %RED%ERROR: Git Bash not found!%RESET%
echo.
echo Git Bash is required to run the hooks on Windows.
echo.
echo Please ensure Git for Windows is installed:
echo   https://git-scm.com/download/win
echo.
echo Or manually run the installation script:
echo   1. Open Git Bash
echo   2. Navigate to this repository
echo   3. Run: ./.githooks/install-hooks.sh
echo.
pause
exit /b 1

:bash_found
echo %GREEN%[OK]%RESET% Found Git Bash: %BASH_PATH%
echo.

REM ==============================================================================
REM Execute installation script
REM ==============================================================================

echo Running installation script...
echo.

REM Get the directory where this batch file is located
set "SCRIPT_DIR=%~dp0"
set "INSTALL_SCRIPT=%SCRIPT_DIR%install-hooks.sh"

REM Convert Windows path to Unix-style path for Git Bash
set "UNIX_SCRIPT=%INSTALL_SCRIPT:\=/%"
set "UNIX_SCRIPT=/%UNIX_SCRIPT::=%"

REM Execute the bash script
"%BASH_PATH%" -c "cd '%CD%' && '%UNIX_SCRIPT%'"

if errorlevel 1 (
    echo.
    echo %RED%ERROR: Installation failed!%RESET%
    echo.
    echo Please check the error messages above.
    echo.
    pause
    exit /b 1
)

REM ==============================================================================
REM Success
REM ==============================================================================

echo.
echo %GREEN%=========================================%RESET%
echo %GREEN% Windows Installation Complete!%RESET%
echo %GREEN%=========================================%RESET%
echo.
echo %CYAN%Important Notes for Windows Users:%RESET%
echo.
echo   %YELLOW%1. Git Bash Required:%RESET%
echo      - All hooks run in Git Bash environment
echo      - Make sure Git Bash is in your PATH
echo.
echo   %YELLOW%2. Line Endings:%RESET%
echo      - Hooks use LF (Unix) line endings
echo      - Configure git to preserve line endings:
echo        git config core.autocrlf input
echo.
echo   %YELLOW%3. Execution:%RESET%
echo      - Git will automatically use Git Bash for hooks
echo      - No additional configuration needed
echo.
echo   %YELLOW%4. Testing:%RESET%
echo      - Test hooks work correctly:
echo        git commit --allow-empty -m "test: TEST-123 Test commit"
echo.
echo   %YELLOW%5. Troubleshooting:%RESET%
echo      - If hooks fail, ensure Git Bash is installed
echo      - Check logs in .git/hooks-logs/
echo      - Verify hooks are executable in Git Bash
echo.
echo %CYAN%Commands work the same on Windows:%RESET%
echo.
echo   - Create feature branch:
echo     git checkout -b feat-PROJ-123-feature develop
echo.
echo   - Bypass hooks (emergency):
echo     set BYPASS_HOOKS=1 ^&^& git commit
echo.
echo   - View configuration:
echo     git config --get-regexp hooks
echo.
echo Press any key to exit...
pause >nul

endlocal
exit /b 0
