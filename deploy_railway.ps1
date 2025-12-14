# Deploy backend to Railway (PowerShell helper)
# Prerequisites: installed railway CLI and logged in (see https://railway.app/docs/cli)
# Usage: run from c:\Website\backend

param(
  [string]$ProjectName = "tunisia-store-backend"
)

Write-Host "Initializing Railway project..."
railway init --name $ProjectName

Write-Host "Deploying backend..."
railway up

Write-Host "Important: In the Railway dashboard set environment variables: JWT_SECRET, CORS_ORIGIN (your frontend URL), NODE_ENV=production"
Write-Host "If you want a managed Postgres, add the Postgres plugin in Railway and set DATABASE_URL. Then modify the backend to use Postgres instead of SQLite (recommended)."