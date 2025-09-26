# Healthcare Chatbot - PowerShell Deployment Script
# Supports multiple deployment platforms

param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('docker', 'heroku', 'local', 'build')]
    [string]$Platform,
    
    [string]$OpenAIKey = $env:OPENAI_API_KEY,
    [string]$BackendName = "healthcare-chatbot-api",
    [string]$FrontendName = "healthcare-chatbot-web"
)

# Colors for output
$Red = "`e[31m"
$Green = "`e[32m"
$Yellow = "`e[33m"
$Blue = "`e[34m"
$Reset = "`e[0m"

function Write-ColorOutput($Color, $Message) {
    Write-Host "$Color$Message$Reset"
}

function Test-Command($Command) {
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

Write-ColorOutput $Blue "🏥 Healthcare Chatbot Deployment Script"
Write-ColorOutput $Blue "Platform: $Platform"
Write-Host ""

switch ($Platform) {
    'docker' {
        Write-ColorOutput $Green "🐳 Deploying with Docker Compose..."
        
        if (-not (Test-Command "docker")) {
            Write-ColorOutput $Red "❌ Docker not found. Please install Docker Desktop."
            exit 1
        }
        
        # Set environment variables
        if ($OpenAIKey) {
            $env:OPENAI_API_KEY = $OpenAIKey
            Write-ColorOutput $Yellow "✅ OpenAI API key configured"
        } else {
            Write-ColorOutput $Yellow "⚠️  No OpenAI API key provided. Fallback system will be used."
        }
        
        # Build and run
        Write-ColorOutput $Blue "Building and starting containers..."
        docker-compose build
        docker-compose up -d
        
        # Check status
        Start-Sleep -Seconds 10
        Write-ColorOutput $Green "📊 Container Status:"
        docker-compose ps
        
        Write-ColorOutput $Green "✅ Deployment Complete!"
        Write-ColorOutput $Green "🌐 Frontend: http://localhost"
        Write-ColorOutput $Green "🔧 Backend: http://localhost:8000"
        Write-ColorOutput $Yellow "📋 View logs: docker-compose logs -f"
        Write-ColorOutput $Yellow "🛑 Stop: docker-compose down"
    }
    
    'heroku' {
        Write-ColorOutput $Green "☁️ Deploying to Heroku..."
        
        if (-not (Test-Command "heroku")) {
            Write-ColorOutput $Red "❌ Heroku CLI not found. Please install from: https://devcenter.heroku.com/articles/heroku-cli"
            exit 1
        }
        
        # Check login
        try {
            heroku auth:whoami | Out-Null
        } catch {
            Write-ColorOutput $Red "❌ Please login to Heroku first: heroku login"
            exit 1
        }
        
        if (-not $OpenAIKey) {
            Write-ColorOutput $Red "❌ OpenAI API key required for Heroku deployment"
            exit 1
        }
        
        Write-ColorOutput $Blue "🔧 Creating Heroku apps..."
        
        # Deploy backend
        Push-Location backend
        
        # Initialize git if needed
        if (-not (Test-Path ".git")) {
            git init
            Write-ColorOutput $Yellow "📦 Initialized git repository"
        }
        
        # Create or configure Heroku app
        try {
            heroku create $BackendName --region us
        } catch {
            Write-ColorOutput $Yellow "⚠️  App $BackendName might already exist"
        }
        
        heroku git:remote -a $BackendName
        
        # Set environment variables
        heroku config:set OPENAI_API_KEY="$OpenAIKey" -a $BackendName
        heroku config:set OPENAI_MODEL="gpt-4" -a $BackendName
        heroku config:set MAX_TOKENS="300" -a $BackendName
        
        # Deploy backend
        git add .
        git commit -m "Deploy Healthcare Chatbot Backend" --allow-empty
        git push heroku main
        
        $backendUrl = (heroku info -s -a $BackendName | Select-String "web_url" | ForEach-Object { $_.Line.Split('=')[1] })
        Write-ColorOutput $Green "✅ Backend deployed: $backendUrl"
        
        Pop-Location
        
        # Deploy frontend
        Push-Location frontend
        
        if (-not (Test-Path ".git")) {
            git init
        }
        
        try {
            heroku create $FrontendName --region us
        } catch {
            Write-ColorOutput $Yellow "⚠️  App $FrontendName might already exist"
        }
        
        heroku git:remote -a $FrontendName
        heroku config:set REACT_APP_API_URL="$backendUrl" -a $FrontendName
        
        git add .
        git commit -m "Deploy Healthcare Chatbot Frontend" --allow-empty
        git push heroku main
        
        $frontendUrl = (heroku info -s -a $FrontendName | Select-String "web_url" | ForEach-Object { $_.Line.Split('=')[1] })
        Write-ColorOutput $Green "✅ Frontend deployed: $frontendUrl"
        
        Pop-Location
        
        Write-ColorOutput $Green "🎉 Heroku Deployment Complete!"
        Write-ColorOutput $Green "Backend:  $backendUrl"
        Write-ColorOutput $Green "Frontend: $frontendUrl"
    }
    
    'local' {
        Write-ColorOutput $Green "💻 Starting local development..."
        
        if ($OpenAIKey) {
            $env:OPENAI_API_KEY = $OpenAIKey
        }
        
        # Start backend in background
        Write-ColorOutput $Blue "🔧 Starting backend server..."
        Start-Process PowerShell -ArgumentList "-Command", "cd backend; python -m pip install -r requirements.txt; python app/main.py"
        
        Start-Sleep -Seconds 5
        
        # Start frontend
        Write-ColorOutput $Blue "🌐 Starting frontend server..."
        Push-Location frontend
        
        if (-not (Test-Path "node_modules")) {
            Write-ColorOutput $Yellow "📦 Installing frontend dependencies..."
            npm install
        }
        
        $env:REACT_APP_API_URL = "http://localhost:8000"
        npm start
        
        Pop-Location
    }
    
    'build' {
        Write-ColorOutput $Green "🔨 Building production assets..."
        
        # Build backend
        Write-ColorOutput $Blue "🔧 Preparing backend..."
        Push-Location backend
        python -m pip install -r requirements.txt
        Write-ColorOutput $Green "✅ Backend dependencies installed"
        Pop-Location
        
        # Build frontend
        Write-ColorOutput $Blue "🌐 Building frontend..."
        Push-Location frontend
        
        if (-not (Test-Path "node_modules")) {
            npm install
        }
        
        $env:REACT_APP_API_URL = "https://your-backend-domain.com"
        npm run build
        
        Write-ColorOutput $Green "✅ Frontend built to ./build/"
        Pop-Location
        
        Write-ColorOutput $Green "🎉 Build Complete!"
        Write-ColorOutput $Yellow "📁 Frontend build: frontend/build/"
        Write-ColorOutput $Yellow "📁 Backend ready: backend/"
    }
}

Write-Host ""
Write-ColorOutput $Blue "📚 For more deployment options, see docs/DEPLOYMENT.md"