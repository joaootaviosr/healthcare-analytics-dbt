@echo off
title Healthcare Analytics - DuckDB UI
cd /d "%~dp0healthcare_dbt"
if errorlevel 1 (
    echo Could not find the healthcare_dbt folder next to this launcher.
    pause
    exit /b 1
)
"%~dp0.venv\Scripts\python.exe" -c "import duckdb; con = duckdb.connect('healthcare.duckdb'); con.execute('CALL start_ui()'); input('DuckDB UI is open. Press Enter here to close it...'); con.close()"
if errorlevel 1 (
    echo DuckDB UI could not start. Another process may be using the database.
    pause
)
