@echo off
REM Build All Services Script for Kafka Database Integration (Windows)
REM This script builds all database integration services and streams

echo 🏗️  Building all Kafka database integration services...

REM Check if Maven is installed
mvn --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Maven is not installed or not in PATH
    exit /b 1
)

REM Check if Java is installed
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Java is not installed or not in PATH
    exit /b 1
)

REM Get script directory
set SCRIPT_DIR=%~dp0
set PROJECT_ROOT=%SCRIPT_DIR%..

echo [INFO] Project root: %PROJECT_ROOT%

REM Array of services and streams to build
set "services=services\user-cdc-processor"
set "streams=streams\bank-balance-streams"

REM Build services
for %%s in (%services%) do (
    set service_path=%PROJECT_ROOT%\%%s
    
    if not exist "!service_path!" (
        echo [WARN] Service directory not found: !service_path!
        goto :next_service
    )
    
    echo [INFO] Building service: %%s
    
    cd "!service_path!"
    
    REM Clean and compile
    mvn clean compile
    if !errorlevel! neq 0 (
        echo [ERROR] Failed to compile %%s
        exit /b 1
    )
    echo [INFO] ✅ Successfully compiled %%s
    
    REM Run tests
    mvn test
    if !errorlevel! neq 0 (
        echo [WARN] ⚠️  Tests failed for %%s (continuing build)
    ) else (
        echo [INFO] ✅ Tests passed for %%s
    )
    
    REM Package
    mvn package -DskipTests
    if !errorlevel! neq 0 (
        echo [ERROR] Failed to package %%s
        exit /b 1
    )
    echo [INFO] ✅ Successfully packaged %%s
    
    :next_service
)

REM Build streams
for %%s in (%streams%) do (
    set stream_path=%PROJECT_ROOT%\%%s
    
    if not exist "!stream_path!" (
        echo [WARN] Stream directory not found: !stream_path!
        goto :next_stream
    )
    
    echo [INFO] Building stream: %%s
    
    cd "!stream_path!"
    
    REM Clean and compile
    mvn clean compile
    if !errorlevel! neq 0 (
        echo [ERROR] Failed to compile %%s
        exit /b 1
    )
    echo [INFO] ✅ Successfully compiled %%s
    
    REM Run tests
    mvn test
    if !errorlevel! neq 0 (
        echo [WARN] ⚠️  Tests failed for %%s (continuing build)
    ) else (
        echo [INFO] ✅ Tests passed for %%s
    )
    
    REM Package
    mvn package -DskipTests
    if !errorlevel! neq 0 (
        echo [ERROR] Failed to package %%s
        exit /b 1
    )
    echo [INFO] ✅ Successfully packaged %%s
    
    :next_stream
)

echo [INFO] 🎉 All database integration services and streams built successfully!

REM Return to project root
cd "%PROJECT_ROOT%"

echo [INFO] Build artifacts location:
for %%s in (%services% %streams%) do (
    set component_path=%PROJECT_ROOT%\%%s
    if exist "!component_path!" (
        for /f "delims=" %%f in ('dir "!component_path!\target\*.jar" /b /a-d 2^>nul ^| findstr /v sources') do (
            echo   - %%s: !component_path!\target\%%f
            goto :found_jar
        )
        :found_jar
    )
)

echo [INFO] 🚀 To run services:
echo   Services: scripts\run-services.bat
echo   Streams: scripts\run-streams.bat
echo   All: docker-compose up -d

echo [INFO] 🗄️  Database setup:
echo   MySQL will be automatically initialized with sample data
echo   Access Adminer at: http://localhost:8085
echo   MySQL credentials: kafka_user/kafka_pass

pause
