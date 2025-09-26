# 🚀 Deploy Backend to Railway

Railway provides free hosting for your backend API.

## Quick Steps:

1. **Go to Railway**: https://railway.app
2. **Sign up/Login** with GitHub
3. **Create New Project** → **Deploy from GitHub repo**
4. **Select your repository** (or upload the `backend/` folder)
5. **Set Environment Variables**:
   - `OPENAI_API_KEY` = your OpenAI key (optional)
   - `PORT` = 8000
6. **Deploy** - Railway will automatically build and deploy

## Alternative: Manual Upload

1. Go to https://railway.app
2. **New Project** → **Empty Project**
3. **Add Service** → **GitHub Repo** or **Upload Files**
4. Upload your `backend/` folder
5. Railway will auto-detect Python and use our `railway.json` config
6. Set environment variables in Railway dashboard
7. Deploy!

## Your API will be available at:
`https://your-project-name.up.railway.app`

Copy this URL - you'll need it for the frontend deployment.