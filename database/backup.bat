@echo off
:: Obtiene la fecha en formato AAAA_MM_DD
for /f %%a in ('wmic os get localdatetime ^| find "."') do set fecha=%%a
set fecha=%fecha:~0,4%_%fecha:~4,2%_%fecha:~6,2%

:: Ruta del archivo de backup
set backup_file=C:\xampp\htdocs\inventario_wsl\database\backups\backup_inventario_wsl_%fecha%.sql

echo Creando backup de base de datos, no cierre esta ventana...
echo Guardando en: %backup_file%

:: Backup con mysqldump
"C:\xampp\mysql\bin\mysqldump.exe" -u root inventario_wsl > "%backup_file%" 2> error_log.txt

:: Validación del backup
if not exist "%backup_file%" (
    echo ERROR: No se pudo generar el backup. Revisa error_log.txt
    type error_log.txt
    exit /b 1
)

:: Subida a Google Drive con Rclone
rclone copy "%backup_file%" drive_backup_db:/Backups/

:: Limpieza de backups locales mayores a 30 días
forfiles /P "C:\xampp\htdocs\inventario_wsl\database\backups" /M *.sql /D -30 /C "cmd /c del @path"

:: Limpieza remota en Google Drive
rclone delete --min-age 30d drive_backup_db:/Backups/

echo ========================================
echo    BACKUP COMPLETADO CORRECTAMENTE
echo ========================================
exit
