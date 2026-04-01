@echo off
:: Source and destination directories
set SOURCE_DIR=C:\development\Spindle\docs\private
set BACKUP_DIR=C:\development\REFERENCE\Spindle\PrivateDocs_Backup

:: Create backup directory if it doesn't exist
if not exist "%BACKUP_DIR%" (
    mkdir "%BACKUP_DIR%"
)

:: Copy all files from the source to the backup directory
xcopy /s /e /y "%SOURCE_DIR%\*" "%BACKUP_DIR%\"

:: Notify user that backup is complete
echo Backup complete!
