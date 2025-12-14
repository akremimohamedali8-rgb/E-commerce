# Deploy frontend to Vercel (PowerShell helper)
# Prerequisites: installed vercel CLI and logged in (`npm i -g vercel` and `vercel login`)
# Usage: run from c:\Website\frontend

param(
  [string]$ProjectName = "tunisia-store-frontend",
  [string]$Prod = "--prod"
)

Write-Host "Building frontend..."
npm run build

Write-Host "Deploying to Vercel..."
vercel $Prod --confirm --name $ProjectName

Write-Host "Deployment finished. Note the deployment URL from vercel output and set it as your frontend URL in Railway CORS_ORIGIN if needed."