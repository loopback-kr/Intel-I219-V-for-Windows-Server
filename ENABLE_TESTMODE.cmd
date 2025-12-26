@echo off
echo ============================================
echo   Intel I219-V Driver - Enable Test Mode
echo ============================================
echo.

:: Check if running as Administrator
net session >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: This script must be run as Administrator.
    echo Right-click and select "Run as administrator"
    pause
    exit /b 1
)

:: Check Secure Boot status
echo Checking Secure Boot status...
for /f "tokens=3" %%a in ('reg query HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\SecureBoot\State /v UEFISecureBootEnabled 2^>nul') do set SECUREBOOT=%%a

if "%SECUREBOOT%"=="0x1" (
    echo.
    echo ============================================
    echo   WARNING: SECURE BOOT IS ENABLED!
    echo ============================================
    echo.
    echo Test signing mode will NOT work with Secure Boot enabled.
    echo You must disable Secure Boot in your BIOS/UEFI first.
    echo.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)

:: Apply bcdedit settings
echo Applying boot configuration changes...
echo.

bcdedit -set loadoptions DISABLE_INTEGRITY_CHECKS
if %ERRORLEVEL% NEQ 0 (
    echo WARNING: Failed to set loadoptions ^(Error: %ERRORLEVEL%^)
    set "HAS_ERRORS=1"
) else (
    echo [OK] Disabled integrity checks
)

bcdedit -set TESTSIGNING ON
if %ERRORLEVEL% NEQ 0 (
    echo WARNING: Failed to enable test signing ^(Error: %ERRORLEVEL%^)
    set "HAS_ERRORS=1"
) else (
    echo [OK] Enabled test signing mode
)

echo.

:: Show warnings if any errors occurred
if defined HAS_ERRORS (
    echo ============================================
    echo   WARNINGS OCCURRED - Review above errors
    echo ============================================
    echo.
)

:: Confirm before reboot
echo Changes require a system reboot to take effect.
echo After reboot, you will see "Test Mode" watermark on desktop.
echo.
choice /C YN /M "Do you want to reboot now"
if %ERRORLEVEL% EQU 1 (
    echo.
    echo Rebooting in 5 seconds...
    shutdown /r /t 5 /c "Enabling Test Signing Mode for Intel I219-V driver"
) else (
    echo.
    echo Reboot cancelled. Remember to restart manually before installing the driver.
)