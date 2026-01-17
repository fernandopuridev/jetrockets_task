# Jetrockets Task (Rails API)


## Requirements (tested)

- Ruby 4.0.1
- Rails 8.1.2
- Postgre 16
- Docker + Docker Compose

## Setup (Docker)

```bash
docker compose up -d --build
```

Run seeds inside the container, fast mode with 10K  of posts:

```bash
SEED_MODE=fast docker compose exec app bin/rails db:seed
```

Or if you want full mode, with 200K of posts:

```bash
SEED_MODE=full docker compose exec app bin/rails db:seed
```

## Setup (Local)

Install PostgreSQL locally and ensure the service is running.
Defaults are `postgres/postgres` from `config/database.yml`.
If your credentials differ, export `DB_USERNAME` and `DB_PASSWORD`.

```bash
bundle install
bin/rails db:prepare
```

Run seeds (fast or full):

```bash
SEED_MODE=fast bin/rails db:seed
SEED_MODE=full bin/rails db:seed
```

Start server:

```bash
bin/rails s
```

## API Endpoints

### Create a post (creates user if missing)

```bash
curl -X POST http://localhost:3000/posts \
  -H "Content-Type: application/json" \
  -d '{"title":"Hello","body":"Body","ip":"10.0.0.1","login":"user1"}'
```

### Rate a post

```bash
curl -X POST http://localhost:3000/posts/1/ratings \
  -H "Content-Type: application/json" \
  -d '{"user_id":1,"value":5}'
```

### Top N posts by average rating

```bash
curl "http://localhost:3000/posts/top?limit=10"
```

### IPs used by multiple authors

```bash
curl "http://localhost:3000/ips/shared"
```

## Seeds

Seed data is generated through the API controllers.

Full mode can take a long time due to 200k posts. Prefer `SEED_MODE=fast` for quick validation.

Fast mode (smaller dataset):

```bash
SEED_MODE=fast bin/rails db:seed
```

Full mode (200k posts, 100 users, 50 IPs):

```bash
SEED_MODE=full bin/rails db:seed
```

Optional batch size:

```bash
SEED_BATCH=2000 SEED_MODE=fast bin/rails db:seed
```

### Docker

```bash
SEED_MODE=fast docker compose exec app bin/rails db:seed
SEED_MODE=full docker compose exec app bin/rails db:seed
```

### Local

```bash
SEED_MODE=fast bin/rails db:seed
SEED_MODE=full bin/rails db:seed
```

## Tests

```bash
bin/rspec
```

## RuboCop

```bash
RUBOCOP_CACHE_ROOT=tmp/rubocop_cache bin/rubocop
```
