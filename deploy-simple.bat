@echo off
echo ====================================
echo Healthcare Chatbot Simple Deployment
echo ====================================

if "%1"=="docker" goto docker
if "%1"=="local" goto local
if "%1"=="build" goto build

echo Usage:
echo   deploy-simple.bat docker    - Deploy with Docker Compose
echo   deploy-simple.bat local     - Start local development
echo   deploy-simple.bat build     - Build production assets
goto end

:docker
echo.
echo [Docker Deployment]
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker not installed
    echo Please install Docker Desktop from: https://docker.com
    goto end
)

echo Building and starting containers...
docker-compose build
docker-compose up -d

echo.
echo Deployment Complete!
echo Frontend: http://localhost
echo Backend:  http://localhost:8000
echo.
echo Commands:
echo   docker-compose ps          - View status
echo   docker-compose logs -f     - View logs  
echo   docker-compose down        - Stop containers
goto end

:local
echo.
echo [Local Development]
echo Starting backend server...
cd backend
start "Backend" cmd /c "python -m pip install -r requirements.txt && python app/main.py"
cd ..

timeout /t 5 /nobreak >nul

echo Starting frontend server...
cd frontend
call npm install
set REACT_APP_API_URL=http://localhost:8000
call npm start
cd ..
goto end

:build
echo.
echo [Production Build]
echo Building backend...
cd backend
python -m pip install -r requirements.txt
echo Backend ready!
cd ..

echo Building frontend...
cd frontend
call npm install
set REACT_APP_API_URL=https://your-backend-domain.com
call npm run build
echo Frontend built to ./build/
cd ..

echo.
echo Build Complete!
echo Frontend: frontend/build/
echo Backend:  backend/
goto end

:end
echo.
echo For more deployment options, see docs/DEPLOYMENT.md