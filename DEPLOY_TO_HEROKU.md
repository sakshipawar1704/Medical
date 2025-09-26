# 🚀 Deploy to Heroku (Complete Stack)

Heroku can host both frontend and backend with custom domains.

## Prerequisites:
- Heroku account (free): https://heroku.com
- Heroku CLI installed: https://devcenter.heroku.com/articles/heroku-cli

## Quick Deploy:

### Option A: Use Our Script
```bash
# Set your OpenAI API key (optional)
$env:OPENAI_API_KEY = "sk-your-key-here"

# Run deployment script
bash deployment/deploy-heroku.sh healthcare-chatbot-api healthcare-chatbot-web
```

### Option B: Manual Steps

1. **Login to Heroku**:
   ```bash
   heroku login
   ```

2. **Deploy Backend**:
   ```bash
   cd backend
   git init
   heroku create your-chatbot-api
   heroku config:set OPENAI_API_KEY="your-key-here"
   git add .
   git commit -m "Deploy backend"
   git push heroku main
   ```

3. **Deploy Frontend**:
   ```bash
   cd ../frontend
   git init  
   heroku create your-chatbot-web
   heroku config:set REACT_APP_API_URL="https://your-chatbot-api.herokuapp.com"
   git add .
   git commit -m "Deploy frontend"
   git push heroku main
   ```

## Your websites will be:
- **Backend API**: https://your-chatbot-api.herokuapp.com
- **Frontend Website**: https://your-chatbot-web.herokuapp.com

## Custom Domain:
- Upgrade to Heroku paid plan
- Add custom domain in Heroku dashboard
- Update DNS settings