@echo off
chcp 65001 >nul
setlocal
title 打包 PDF 批处理器
cd /d "%~dp0"

set "LOG=%~dp0build_log.txt"
if exist "%LOG%" del "%LOG%"

echo ========================================== >> "%LOG%"
echo  build started  %date% %time% >> "%LOG%"
echo  workdir: %~dp0 >> "%LOG%"
echo ========================================== >> "%LOG%"

echo.
echo [1/4] 检查 Python ...
python --version >nul 2>&1
if errorlevel 1 goto :nopython
python --version >> "%LOG%" 2>&1

echo [2/4] 安装依赖（1-2 分钟，别关窗口）
echo [2/4] 安装依赖 >> "%LOG%"
python -m pip install --disable-pip-version-check -r requirements.txt pyinstaller -i https://pypi.tuna.tsinghua.edu.cn/simple >> "%LOG%" 2>&1
if errorlevel 1 (
    echo     国内镜像失败，改用默认源重试 ...
    echo     retry with default index >> "%LOG%"
    python -m pip install --disable-pip-version-check -r requirements.txt pyinstaller >> "%LOG%" 2>&1
)
if errorlevel 1 goto :error

echo [3/4] 打包中（1-3 分钟，屏幕上没动静是正常的）
echo [3/4] pyinstaller >> "%LOG%"
python -m PyInstaller --noconfirm --clean --onefile --windowed --name PdfToolbox --log-level=WARN main.py >> "%LOG%" 2>&1
if errorlevel 1 goto :error

echo [4/4] 检查产物
if not exist "dist\PdfToolbox.exe" goto :nodist

echo.
echo ==========================================
echo  打包成功
echo  路径：%~dp0dist\PdfToolbox.exe
for %%A in ("dist\PdfToolbox.exe") do echo  大小：%%~zA 字节
echo ==========================================
start "" explorer "%~dp0dist"
pause
exit /b 0

:nopython
echo.
echo [失败] 系统里找不到 python 命令。
echo   1. 在命令行里试：py -3 --version
echo   2. 若 py 能用，说明 python 没加进 PATH，重装时勾选 "Add python.exe to PATH"
echo   3. 若两个都不行，Python 没装好
echo.
pause
exit /b 1

:nodist
echo.
echo [失败] PyInstaller 跑完了，但 dist 里没有 exe。
echo   完整日志：%~dp0build_log.txt
echo.
pause
exit /b 1

:error
echo.
echo [失败] 见下方提示，完整日志已写入：
echo   %~dp0build_log.txt
echo.
echo 最后几行日志：
powershell -NoProfile -Command "Get-Content -LiteralPath '%LOG%' -Tail 12"
echo.
pause
exit /b 1
