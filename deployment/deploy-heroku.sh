#!/bin/bash

# Healthcare Chatbot - Heroku Deployment Script
echo "🚀 Deploying Healthcare Chatbot to Heroku..."

# Colors for output
RED='\\033[0;31m'
GREEN='\\033[0;32m'
YELLOW='\\033[1;33m'
NC='\\033[0m' # No Color

# Check if Heroku CLI is installed
if ! command -v heroku &> /dev/null; then
    echo -e "${RED}❌ Heroku CLI not found. Please install it from: https://devcenter.heroku.com/articles/heroku-cli${NC}"
    exit 1
fi

# Check if user is logged in to Heroku
if ! heroku auth:whoami &> /dev/null; then
    echo -e "${YELLOW}⚠️  Please login to Heroku first:${NC}"
    echo "heroku login"
    exit 1
fi

# Set app names (change these to your preferred names)
BACKEND_APP_NAME="${1:-healthcare-chatbot-api}"
FRONTEND_APP_NAME="${2:-healthcare-chatbot-web}"

echo -e "${YELLOW}📦 Backend App Name: ${BACKEND_APP_NAME}${NC}"
echo -e "${YELLOW}📦 Frontend App Name: ${FRONTEND_APP_NAME}${NC}"

# Deploy Backend
echo -e "${GREEN}🔧 Deploying Backend...${NC}"

# Create backend app
heroku create $BACKEND_APP_NAME --region us

# Set environment variables
echo -e "${YELLOW}⚙️  Setting environment variables...${NC}"
heroku config:set OPENAI_API_KEY="$OPENAI_API_KEY" -a $BACKEND_APP_NAME
heroku config:set OPENAI_MODEL="gpt-4" -a $BACKEND_APP_NAME
heroku config:set MAX_TOKENS="300" -a $BACKEND_APP_NAME
heroku config:set BACKEND_HOST="0.0.0.0" -a $BACKEND_APP_NAME

# Add buildpack for Python
heroku buildpacks:add heroku/python -a $BACKEND_APP_NAME

# Initialize git repo for backend if not exists
cd backend
if [ ! -d ".git" ]; then
    git init
    heroku git:remote -a $BACKEND_APP_NAME
fi

# Add and commit files
git add .
git commit -m "Deploy Healthcare Chatbot Backend"

# Deploy to Heroku
git push heroku main

# Get backend URL
BACKEND_URL=$(heroku info -s -a $BACKEND_APP_NAME | grep web_url | cut -d= -f2)
echo -e "${GREEN}✅ Backend deployed at: ${BACKEND_URL}${NC}"

cd ..

# Deploy Frontend
echo -e "${GREEN}🔧 Deploying Frontend...${NC}"

# Create frontend app
heroku create $FRONTEND_APP_NAME --region us

# Set environment variables for frontend
heroku config:set REACT_APP_API_URL="$BACKEND_URL" -a $FRONTEND_APP_NAME

# Add buildpack for Node.js
heroku buildpacks:add heroku/nodejs -a $FRONTEND_APP_NAME

# Initialize git repo for frontend if not exists
cd frontend
if [ ! -d ".git" ]; then
    git init
    heroku git:remote -a $FRONTEND_APP_NAME
fi

# Add and commit files
git add .
git commit -m "Deploy Healthcare Chatbot Frontend"

# Deploy to Heroku
git push heroku main

# Get frontend URL
FRONTEND_URL=$(heroku info -s -a $FRONTEND_APP_NAME | grep web_url | cut -d= -f2)
echo -e "${GREEN}✅ Frontend deployed at: ${FRONTEND_URL}${NC}"

cd ..

echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo -e "${GREEN}Backend:  ${BACKEND_URL}${NC}"
echo -e "${GREEN}Frontend: ${FRONTEND_URL}${NC}"
echo -e "${YELLOW}📝 Don't forget to update CORS settings in backend if needed${NC}"