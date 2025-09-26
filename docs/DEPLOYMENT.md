# 🚀 Deployment Guide - Healthcare Chatbot

This guide explains multiple deployment options for the Healthcare Chatbot. Choose the method that best fits your environment.

- Option A: Docker (recommended for local/VM/server)
- Option B: Heroku (PaaS - easy backend/frontend hosting)
- Option C: Vercel + Railway (Frontend + Backend)
- Option D: AWS ECS/Kubernetes (production-grade)

Before deploying, ensure you have the .env set correctly.

## Option A: Docker Compose (Local/Server)

Prerequisites:
- Docker Desktop (Windows/macOS) or Docker Engine (Linux)
- Docker Compose

1) Build and run
```bash
# From project root
docker compose build
docker compose up -d

# Check services
docker compose ps
```

2) Access services
- Backend API: http://localhost:8000
- Frontend UI: http://localhost

3) Set OpenAI API (optional)
```bash
# Windows PowerShell
$env:OPENAI_API_KEY="sk-..."
$env:REACT_APP_API_URL="http://localhost:8000"
docker compose up -d --build
```

4) Logs and troubleshooting
```bash
docker compose logs -f backend
docker compose logs -f frontend
```

5) Stop
```bash
docker compose down
```

## Option B: Heroku (Backend + Frontend)

Prerequisites:
- Heroku CLI installed
- Heroku account

1) Login and deploy using helper script:
```bash
# Set API key in your shell before running
$env:OPENAI_API_KEY="sk-your-key"

bash deployment/deploy-heroku.sh <backend-app-name> <frontend-app-name>
```

2) Manual steps (if needed):
- Create Heroku app for backend in backend/
- Create Heroku app for frontend in frontend/
- Set REACT_APP_API_URL on frontend to backend URL

## Option C: Vercel (Frontend) + Railway (Backend)

Backend on Railway:
1) Create a new Project and select the backend folder
2) Set variables:
   - OPENAI_API_KEY=sk-...
   - BACKEND_PORT=8000
3) Deploy

Frontend on Vercel:
1) Import frontend folder in Vercel
2) Set Environment Variable:
   - REACT_APP_API_URL=https://<your-backend-railway-url>
3) Deploy

## Option D: AWS ECS/Kubernetes

- Build and push Docker images to ECR:
```bash
# Backend
docker build -t healthcare-chatbot-backend ./backend
# Frontend
docker build -t healthcare-chatbot-frontend ./frontend

# Tag and push to your ECR repos (replace with your account/region)
```

- Apply manifests (if using EKS/Kubernetes):
```bash
kubectl apply -f deployment/aws-deploy.yml
```

## Nginx Production Reverse Proxy (Optional)
- Use docker-compose.prod.yml for a full production stack with Nginx, Redis, and optional monitoring.

## Security Checklist
- Do not commit your real .env
- Set CORS to your frontend domain in production
- Use HTTPS in production
- Store secrets in platform secret managers

## Troubleshooting
- 502/504 on frontend: check backend health and CORS
- CORS errors: ensure backend allows your frontend origin
- API 500: check backend logs
- Frontend blank page: verify REACT_APP_API_URL
