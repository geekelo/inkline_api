# Inkline API

Rails API backend for Inkline. Separate repository from the frontend.

## Features

- Email/password auth (`POST /api/v1/auth/signup`, `POST /api/v1/auth/signin`)
- JWT session auth
- Pages sync (`GET/PUT /api/v1/pages`)
- Habits/streaks sync (`GET/PUT /api/v1/habits`)
- Library sync (`GET/PUT /api/v1/library`)
- Bootstrap payload (`GET /api/v1/bootstrap`)

## Setup

```bash
cd inkline_api
bundle install
cp .env.example .env
# set JWT_SECRET and DB_* as needed
bin/rails db:prepare
PORT=3001 bin/rails server
```

## Auth

### Sign up

`POST /api/v1/auth/signup`

```json
{ "name": "Ada", "email": "ada@example.com", "password": "secret123" }
```

### Sign in

`POST /api/v1/auth/signin`

```json
{ "email": "ada@example.com", "password": "secret123" }
```

Both return `{ "token": "...", "user": { ... } }`.

Send `Authorization: Bearer <token>` on later requests.
