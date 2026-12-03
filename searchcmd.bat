@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: --- Настройки ---
set ROOT=lab_project
set SEARCH_WORD=Ver
set OUT=z.log

:: Проверка наличия папки
if not exist "%ROOT%" (
    echo ОШИБКА: Папка "%ROOT%" не найдена!
    echo Сначала запустите make_project.bat
    pause
    exit /b
)

:: --- 1. Шапка отчета ---
echo ================================================== > "%OUT%"
echo Отчёт о поиске >> "%OUT%"
echo ================================================== >> "%OUT%"
echo Дата и время:     %date% %time% >> "%OUT%"
echo Пользователь:     %USERNAME% >> "%OUT%"
echo Компьютер:        %COMPUTERNAME% >> "%OUT%"
echo Рабочий каталог:  %CD% >> "%OUT%"
echo Лог-файл:         %OUT% >> "%OUT%"
echo Искомый фрагмент: "%SEARCH_WORD%" >> "%OUT%"
echo -------------------------------------------------- >> "%OUT%"
echo. >> "%OUT%"

set TOTAL_FILES=0
set FILES_WITH_MATCHES=0
set TOTAL_MATCHES=0

:: --- 2. Поиск файлов ---
for /f "delims=" %%F in ('dir /s /b /o:n "%ROOT%\*.txt" 2^>nul') do (
    set /a TOTAL_FILES+=1
    set COUNT=0
    
    :: Считаем количество совпадений в файле
    for /f %%C in ('type "%%F" ^| findstr /c:"%SEARCH_WORD%" ^| find /c /v ""') do (
        set COUNT=%%C
    )
    
    :: Делаем путь относительным (убираем C:\... и меняем \ на /)
    set FILEPATH=%%F
    call set FILEPATH=%%FILEPATH:%CD%\=.%%
    set FILEPATH=!FILEPATH:\=/!
    
    :: Если совпадения есть
    if !COUNT! GTR 0 (
        set /a FILES_WITH_MATCHES+=1
        set /a TOTAL_MATCHES+=!COUNT!
        
        echo Файл: !FILEPATH! >> "%OUT%"
        echo   Совпадений: !COUNT! >> "%OUT%"
        echo   Строки: >> "%OUT%"
        
        :: Выводим строки с номерами (флаг /n)
        for /f "delims=" %%L in ('findstr /n /c:"%SEARCH_WORD%" "%%F"') do (
            echo     %%L >> "%OUT%"
        )
        echo. >> "%OUT%"
    ) else (
        echo Файл: !FILEPATH! >> "%OUT%"
        echo   Совпадений: 0 >> "%OUT%"
        echo. >> "%OUT%"
    )
)

:: --- 3. Сводка ---
echo ================================================== >> "%OUT%"
echo Сводка >> "%OUT%"
echo ================================================== >> "%OUT%"
echo Всего .txt-файлов проверено:         !TOTAL_FILES! >> "%OUT%"
echo Файлов с совпадениями:               !FILES_WITH_MATCHES! >> "%OUT%"
echo Всего строк с фрагментом "%SEARCH_WORD%": !TOTAL_MATCHES! >> "%OUT%"
echo. >> "%OUT%"
echo Результат: найдено !TOTAL_MATCHES! совпадений. >> "%OUT%"

echo.
echo Готово! Отчет сохранен в %OUT%
pause
endlocal