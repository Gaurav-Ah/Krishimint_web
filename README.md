# KRISHIMENT — Farmer–Labour Hiring & Crop Market Intelligence Platform

Production-ready full-stack web application built with **React (Vite + Tailwind CSS)** and **Django 6.0 + DRF + XGBoost/scikit-learn ML**.

## Architecture
- **Frontend (`frontend/`):** Unified React SaaS web app supporting both **Farmer** and **Labour** roles (Phone + OTP auth, Job Management, ML Crop Price Forecasting, Weather Widget, Voice-to-Job Assist, and Official Indian Government Schemes).
- **Backend (`backend/`):** Django REST Framework + SimpleJWT + in-memory cached `.joblib` ML inference + MySQL (or SQLite for local dev).
- **Legacy Mobile (`apps/`):** Archived Flutter apps.

## Local Development
### Backend (Django)
```bash
cd backend
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### Frontend (React + Vite)
```bash
cd frontend
npm install
npm run dev
```
Open `http://localhost:5173`.

## Production Deployment
- **Backend (Render / Railway):** Deploy via [render.yaml](render.yaml) or [Dockerfile](Dockerfile) (`gunicorn` + `whitenoise`).
- **Frontend (Vercel):** Import the repo with **Root Directory = `frontend`**, **Build Command = `npm run build`**, **Output Directory = `dist`**, and set `VITE_API_URL` to your Render backend URL.

## Maintainer
- **Gaurav Ahire** — [gauravahire098@gmail.com](mailto:gauravahire098@gmail.com)
