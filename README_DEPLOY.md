Hosting with Docker (quick guide)

Overview
- This repo now includes Dockerfiles for frontend and backend and a `docker-compose.yml` at the repository root.
- The frontend is built with Vite and served by nginx. nginx proxies `/api` (and sockets) to the backend service.
- The backend runs Node/Express and uses an on-disk SQLite DB stored at `./backend/data` (persisted as a host volume).

Prepare env
1. Copy the example env file:
   - PowerShell:
     ```powershell
     Copy-Item -Path .\backend\.env.production.example -Destination .\backend\.env.production
     ```
2. Edit `backend/.env.production` and set `JWT_SECRET` to a strong random value and update `CORS_ORIGIN` to your final frontend domain (or `http://localhost` for testing).

Build and run (local / VPS)
- Ensure Docker and Docker Compose are installed.
- From the repository root (where `docker-compose.yml` lives) run:
  ```powershell
  docker compose up -d --build
  ```
- The frontend will be available on port 80 and backend on port 4000.

Quick public exposure (temporary) with ngrok
- If you want to quickly share the site with someone without DNS/SSL setup, use ngrok to expose port 80.
- Install ngrok, then run (PowerShell):
  ```powershell
  ngrok http 80
  ```
- ngrok will print a public HTTPS URL that tunnels to your local site.

Notes and production considerations
- SSL: For production, point a domain to your VPS and terminate TLS (LetsEncrypt + nginx is common). The compose setup above assumes you will run behind a reverse proxy or expose ports 80/443.
- JWT Cookies: For cookies to be secure, set `NODE_ENV=production` and `CORS_ORIGIN` accurately; cookies use `secure:true` when `NODE_ENV` is `production`.
- Database: SQLite is fine for small low-traffic deployments but consider migrating to Postgres or MySQL for concurrency and backups.
- Images: Currently product `image` can be a data URL or emoji stored in DB — for production, consider using object storage (S3) and storing URLs in DB.

Alternative quick deployment (managed services)
- Frontend: Vercel or Netlify (deploy `frontend` via `npm run build`), they provide automatic HTTPS.
- Backend: Railway, Render, Fly.io or Heroku. On these, set `DATABASE_FILE` to a mounted persistent volume or use a managed DB.

If you want, I can:
- Create a small SSL-enabled nginx reverse-proxy in the compose file and request Let’s Encrypt certs automatically (requires domain + port 80/443 forwarded on your host), OR
- Provide step-by-step instructions for deploying frontend to Vercel and backend to Railway (fastest managed option).
 
Production with Traefik (automatic TLS)
- A `docker-compose.prod.yml` is included that runs `traefik` alongside your frontend and backend. Traefik will request Let's Encrypt certificates for the `DOMAIN` you supply when DNS points to the host.

Quick steps:
1. Copy or create a `.env` at repo root with `DOMAIN` and `LETSENCRYPT_EMAIL`, or set them in the environment. You can start from `.env.prod.example`.
2. Make sure DNS A record for `DOMAIN` points at your server public IP and ports 80/443 are reachable.
3. Copy backend env example and set production secrets:
  ```powershell
  Copy-Item -Path .\backend\.env.production.example -Destination .\backend\.env.production
  notepad .\backend\.env.production
  ```
4. Create the letsencrypt folder and restrict access (on Linux set mode 600). On your host ensure `./proxy/letsencrypt` exists and is writable by Docker.
5. Start production compose:
  ```powershell
  docker compose -f docker-compose.prod.yml up -d --build
  ```

Notes:
- Traefik needs ports 80 and 443 open and DNS to be configured. Without DNS it will not be able to obtain Let’s Encrypt certs.
- If you prefer not to host the backend on the same host, you can still point Traefik to a remote backend by changing labels and `proxy_pass` settings, but using a managed host (Railway/Render) may be simpler.

Managed (fast) option — Vercel frontend + Railway backend
------------------------------------------------------
This is a quick, low-ops way to make your site public. Vercel hosts the static frontend with HTTPS automatically. Railway runs the Node API and can provide a managed Postgres DB (recommended instead of SQLite for production).

High-level steps:
1. Create accounts on Vercel (https://vercel.com) and Railway (https://railway.app).
2. Frontend: deploy to Vercel
   - Install Vercel CLI (PowerShell):
     ```powershell
     npm i -g vercel
     vercel login
     ```
   - From `c:\Website\frontend` run:
     ```powershell
     vercel --prod
     ```
   - When prompted set the project name, confirm the framework (Vite) and the build command `npm run build` and output directory `dist`.

3. Backend: deploy to Railway
   - Install Railway CLI (see https://railway.app/docs/cli). Example using npm (if supported):
     ```powershell
     npm i -g railway
     railway login
     ```
   - From `c:\Website\backend` you can either deploy by linking the repository or use `railway up` to create a project and deploy.
   - Recommend switching from SQLite to Postgres for production. Railway provides a Postgres plugin you can attach and then change your backend to use Postgres or set an environment variable `DATABASE_URL` and adapt `db.js`.

Environment variables to set (on Railway and Vercel):
- `JWT_SECRET` = a long random secret string (do not use `admin123`).
- `CORS_ORIGIN` = your frontend URL (e.g., `https://your-app.vercel.app`).
- `NODE_ENV` = `production`.

Example Railway deploy steps (quick):
```powershell
# in backend folder
railway init               # creates a Railway project
railway link               # link to the project (if needed)
railway up                 # deploys the service
# Set env vars in Railway dashboard or via CLI
railway variables set JWT_SECRET "$(openssl rand -hex 32)"
railway variables set CORS_ORIGIN "https://your-app.vercel.app"
``` 

Notes and recommendations:
- If you keep SQLite, ensure Railway provides a persistent volume or use a cloud file store — otherwise use Postgres.
- Update the frontend `vercel.json` `routes` to proxy `/api` to the Railway backend URL or set `CORS_ORIGIN` and call the full API URL from the frontend (recommended).
- After both services are deployed, update `CORS_ORIGIN` to the final frontend domain and set the backend cookie options for production (`secure: true`).

If you'd like, I can:
- Create a small migration and code changes to let the backend use Postgres via `DATABASE_URL` and a minimal knex/pg setup, OR
- Walk through the Vercel + Railway deploy interactively (I will provide every CLI command and copy/paste-ready env values).
