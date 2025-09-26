# 🩺 Healthcare Chatbot - Complete with Deployment

A modern healthcare assistant chatbot powered by OpenAI GPT-4 that provides guidance for common health concerns while maintaining safety standards and medical disclaimers.

![Healthcare Chatbot](https://img.shields.io/badge/Python-FastAPI-blue)
![React](https://img.shields.io/badge/Frontend-React%20TypeScript-61dafb)
![OpenAI](https://img.shields.io/badge/AI-OpenAI%20GPT--4-green)
![Docker](https://img.shields.io/badge/Deploy-Docker-blue)

## ✨ Features

- **🤖 Intelligent Health Guidance**: Uses OpenAI GPT-4 to provide healthcare advice
- **⚡ Smart Fallback System**: Works even without OpenAI API key using built-in responses
- **🎯 Severity Assessment**: Automatically categorizes symptoms as mild or serious
- **💬 Modern Chat Interface**: ChatGPT/Gemini-style UI with smooth animations
- **📚 Conversation History**: Stores all interactions in JSON database
- **📱 Responsive Design**: Works seamlessly on desktop and mobile devices
- **🚀 Multiple Deployment Options**: Docker, Heroku, Vercel, AWS ready

## 🚀 Quick Start

### Method 1: Simple Deployment Script (Recommended)

```bash
# Local development
.\deploy-simple.bat local

# Production build
.\deploy-simple.bat build

# Docker deployment (if Docker installed)
.\deploy-simple.bat docker
```

### Method 2: Manual Setup

```bash
# 1. Setup environment
copy .env.example .env
# Edit .env with your OpenAI API key (optional)

# 2. Start Backend
cd backend
start.bat

# 3. Start Frontend (new terminal)
cd frontend
npm install
npm start

# 4. Open http://localhost:3000
```

## 🚀 Deployment Options

### Docker Deployment (Recommended)

```bash
# Build and start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Production Docker Stack

```bash
# Use production configuration with Redis, monitoring
docker-compose -f docker-compose.prod.yml up -d
```

### Cloud Deployment

#### Option A: Heroku (Both Frontend & Backend)
```bash
# Set your OpenAI API key
export OPENAI_API_KEY="sk-your-key"

# Run deployment script
bash deployment/deploy-heroku.sh your-backend-name your-frontend-name
```

#### Option B: Vercel (Frontend) + Railway (Backend)
1. **Backend on Railway**:
   - Import `backend/` folder
   - Set `OPENAI_API_KEY` environment variable
   - Deploy automatically

2. **Frontend on Vercel**:
   - Import `frontend/` folder  
   - Set `REACT_APP_API_URL` to your Railway backend URL
   - Deploy automatically

#### Option C: AWS ECS/Kubernetes
```bash
# Build and push Docker images to ECR
docker build -t healthcare-backend ./backend
docker build -t healthcare-frontend ./frontend

# Deploy using Kubernetes manifests
kubectl apply -f deployment/aws-deploy.yml
```

## 📁 Complete Project Structure

```
HealthCare ChatBot/
├── README.md                    # Main documentation  
├── deploy-simple.bat            # Simple deployment script
├── docker-compose.yml           # Docker development
├── docker-compose.prod.yml      # Docker production
├── .env.example                 # Environment template
├── .env.production              # Production environment template
├── backend/
│   ├── app/main.py             # FastAPI application
│   ├── requirements.txt        # Python dependencies
│   ├── Dockerfile             # Backend container
│   ├── Procfile               # Heroku configuration
│   ├── railway.json           # Railway configuration
│   └── start.bat              # Windows startup
├── frontend/
│   ├── src/App.tsx            # React application
│   ├── src/App.css            # Healthcare styling
│   ├── Dockerfile             # Frontend container
│   ├── nginx.conf             # Production web server
│   ├── vercel.json            # Vercel configuration
│   └── WARP.md                # Development guide
├── deployment/
│   ├── deploy-heroku.sh       # Heroku deployment
│   ├── aws-deploy.yml         # AWS/Kubernetes
│   └── deploy.ps1             # PowerShell script
└── docs/
    ├── DEPLOYMENT.md          # Complete deployment guide
    ├── API_REFERENCE.md       # API documentation
    └── SETUP_GUIDE.md         # Detailed setup guide
```

## 🔧 Environment Configuration

### Development (.env)
```env
OPENAI_API_KEY=sk-your-dev-key-here
REACT_APP_API_URL=http://localhost:8000
```

### Production (.env.production)
```env
OPENAI_API_KEY=sk-your-prod-key-here
REACT_APP_API_URL=https://your-backend-domain.com
ENVIRONMENT=production
LOG_LEVEL=INFO
```

## 🧪 Testing Deployments

### Test Local Build
```bash
# Backend
cd backend && python -m pip install -r requirements.txt
cd .. && python backend/app/main.py

# Frontend  
cd frontend && npm install && npm run build
```

### Test Docker Build
```bash
# Test backend container
docker build -t test-backend ./backend
docker run -p 8000:8000 test-backend

# Test frontend container  
docker build -t test-frontend ./frontend
docker run -p 80:80 test-frontend
```

## 📊 Deployment Validation

After deployment, verify:

✅ **Backend Health**: `GET /health` returns healthy status  
✅ **Frontend Load**: Application loads without errors  
✅ **API Connection**: Frontend can reach backend  
✅ **Chat Function**: Can send/receive messages  
✅ **Fallback System**: Works without OpenAI key  
✅ **Mobile Responsive**: Works on mobile devices  

## 🔒 Production Security Checklist

- [ ] OpenAI API key stored securely (not in code)
- [ ] HTTPS enabled for production domains  
- [ ] CORS configured for specific domains only
- [ ] Rate limiting enabled
- [ ] Error logging configured
- [ ] Health checks implemented
- [ ] Backup strategy defined

## 📚 Documentation Links

- **[Complete Deployment Guide](docs/DEPLOYMENT.md)** - All deployment methods
- **[API Reference](docs/API_REFERENCE.md)** - Backend API documentation  
- **[Setup Guide](docs/SETUP_GUIDE.md)** - Detailed installation steps
- **[Warp Guide](frontend/WARP.md)** - Terminal development guide

## 🆘 Troubleshooting Deployments

### Common Issues

**Docker build fails:**
```bash
# Clear Docker cache
docker system prune -a
docker-compose build --no-cache
```

**Frontend can't reach backend:**
```bash
# Check REACT_APP_API_URL environment variable
echo $REACT_APP_API_URL

# Verify CORS configuration in backend
```

**Heroku deployment fails:**
```bash
# Check Heroku logs
heroku logs --tail -a your-app-name

# Verify buildpack
heroku buildpacks -a your-app-name
```

**Container won't start:**
```bash
# Check container logs
docker-compose logs service-name

# Verify environment variables
docker-compose config
```

## ⚠️ Medical Disclaimer

This chatbot provides general health information only and is NOT a substitute for professional medical advice. Always consult qualified healthcare professionals for medical concerns.

---

**🎉 Your Healthcare Chatbot is now ready for deployment!** Choose the method that best fits your needs and infrastructure.