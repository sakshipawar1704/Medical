# 🚀 Deploy Frontend to Vercel

Vercel provides free hosting for your React frontend.

## Quick Steps:

1. **Go to Vercel**: https://vercel.com
2. **Sign up/Login** with GitHub
3. **Import Project** → **Import Git Repository**
4. **Select your repository** (or upload the `frontend/` folder)
5. **Configure Project**:
   - Framework Preset: **Create React App**
   - Root Directory: `frontend/` (if importing whole repo)
6. **Set Environment Variables**:
   - `REACT_APP_API_URL` = your Railway backend URL
   - Example: `https://healthcare-chatbot-backend.up.railway.app`
7. **Deploy** - Vercel will build and deploy automatically

## Alternative: Drag & Drop

1. Build your frontend locally:
   ```bash
   cd frontend
   npm run build
   ```
2. Go to https://vercel.com/new
3. **Drag and drop** the `build/` folder
4. Set environment variable `REACT_APP_API_URL`
5. Deploy!

## Your website will be available at:
`https://your-project-name.vercel.app`

## Custom Domain (Optional)
- Go to your Vercel project settings
- Add your custom domain
- Follow DNS setup instructions