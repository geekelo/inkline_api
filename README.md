# Inkline API

Rails API backend for [Inkline](../inkline). Lives in its own repository.

## Features

- Google Sign-In (`POST /api/v1/auth/google`)
- JWT session auth
- Pages sync (`GET/PUT /api/v1/pages`)
- Habits/streaks sync (`GET/PUT /api/v1/habits`)
- Bootstrap payload (`GET /api/v1/bootstrap`)

## Setup

Requires PostgreSQL running locally (default DB: `inkline_api_development`).

```bash
cd inkline_api
bundle install
cp .env.example .env
# set GOOGLE_CLIENT_ID, JWT_SECRET, and DB_* if needed
bin/rails db:prepare
PORT=3001 bin/rails server
```

Google Cloud Console:

1. Create an OAuth 2.0 Client ID (Web application)
2. Add authorized JavaScript origins: `http://localhost:5180` (Inkline Vite port)
3. Put the client ID in `.env` here and in the Inkline frontend `.env`

## Auth flow

1. Frontend gets a Google ID token via Google Identity Services
2. `POST /api/v1/auth/google` with `{ "credential": "<id-token>" }`
3. API verifies the token, upserts the user, returns `{ token, user }`
4. Frontend sends `Authorization: Bearer <token>` on later requests
# inkline_api
