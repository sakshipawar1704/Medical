@echo off
echo 🏥 Starting Healthcare Chatbot Backend...

REM Check if virtual environment exists
if not exist "venv" (
    echo 📦 Creating virtual environment...
    python -m venv venv
)

REM Activate virtual environment
echo 🔄 Activating virtual environment...
call venv\Scripts\activate.bat

REM Install dependencies
echo 📥 Installing dependencies...
pip install -r requirements.txt

REM Check for environment file
if not exist "../.env" (
    echo ⚠️  No .env file found. Please copy .env.example to .env and add your OpenAI API key.
    pause
    exit /b 1
)

REM Start the server
echo 🚀 Starting FastAPI server...
cd app && python main.py