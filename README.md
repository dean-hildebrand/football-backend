# football-backend

A Rails 8.1 JSON API that mirrors a subset of [football-data.org](https://www.football-data.org/) (leagues, seasons, teams, squads, standings) into a local database and serves it to a frontend over a versioned REST API.

The upstream API has a strict 10 requests/minute free tier, so the design treats it as a slow source of truth: a rake task pulls and upserts; the HTTP layer only ever reads from the local DB.

---

## Tech stack

- **Ruby** 3.2.11 (`.ruby-version`)
- **Rails** 8.1, API-only
- **SQLite** for development and test (swap-in via `config/database.yml`)
- **Faraday** + `faraday-retry` for the upstream HTTP client
- **Solid** Queue / Cache / Cable (DB-backed, no Redis)
- **RSpec**, **FactoryBot**, **WebMock** for testing
- **rack-cors** for cross-origin access from the frontend
- **Kamal** + **Thruster** for deploys

## Quickstart

```bash
git clone <repo>
cd football-backend
bundle install
bin/rails db:setup            # create + migrate + seed (no seeds yet)

# Configure your football-data API token (see below)
EDITOR=vim bin/rails credentials:edit

# Pull data for one or more competitions
bin/rails 'sync:all[PL]'      # default
bin/rails 'sync:all[PL PD]'   # several at once

bin/rails server               # http://localhost:3000
```

### Getting a football-data API token

1. Register a free account at <https://www.football-data.org/client/register>.
2. Confirm your email and copy the token from your account page.
3. Add it to encrypted credentials:

   ```bash
   EDITOR=vim bin/rails credentials:edit
   ```

   ```yaml
   football_data_token: YOUR_TOKEN_HERE
   ```

The client reads `Rails.application.credentials.football_data_token` and raises at construction if it's missing. The free tier limits you to 10 requests per minute and a curated list of competitions (Premier League `PL`, La Liga `PD`, Bundesliga `BL1`, Serie A `SA`, Ligue 1 `FL1`, etc.).

### Frontend CORS

`config/initializers/cors.rb` reads `FRONTEND_ORIGIN` (defaulting to `http://localhost:5173` for Vite). Set it in your deployment environment to match the frontend host.

---

## API endpoints

All responses are JSON with a `{ "data": ... }` envelope. Paginated collections also include a `meta` object. All routes are mounted under `/api/v1`.

| Method | Path | Description |
| ------ | ---- | ----------- |
| GET | `/api/v1/status` | Per-league sync freshness and team counts (operational health) |
| GET | `/api/v1/leagues` | All leagues, alphabetised by name |
| GET | `/api/v1/leagues/:id` | One league |
| GET | `/api/v1/leagues/:league_id/teams` | Teams in a league (paginated) |
| GET | `/api/v1/leagues/:league_id/standings` | Current-season standings for a league |
| GET | `/api/v1/teams/:id` | One team |
| GET | `/api/v1/teams/:team_id/players` | Squad for a team (paginated) |
| GET | `/up` | Rails liveness check (boots without raising → 200) |

### Pagination

Collection endpoints accept `?page=` and `?per_page=` (capped at 100, default 25) and return:

```json
{
  "data": [ ... ],
  "meta": { "page": 1, "per_page": 25, "total_count": 20, "total_pages": 1 }
}
```

### Errors

A missing resource returns `404` with `{ "error": "Couldn't find League with 'id'=999" }`.

### `/api/v1/status` example

```json
{
  "data": {
    "current_time": "2026-06-01T10:00:00Z",
    "leagues": [
      {
        "code": "PD",
        "name": "La Liga",
        "teams_count": 20,
        "last_synced_at": "2026-06-01T09:55:00Z",
        "seconds_since_sync": 300
      }
    ]
  }
}
```

Use this from monitoring/uptime checks to detect a stalled sync — `seconds_since_sync` rises every minute the rake task hasn't run.

---

## Schema / ERD

```
┌─────────┐ 1   * ┌─────────┐ 1   * ┌──────────┐
│ leagues │──────▶│ seasons │──────▶│standings │◀──┐
└─────────┘       └─────────┘       └──────────┘   │
     │ 1                                            │
     │                                              │ *
     │ *                                            │
┌─────────┐ 1                                  * ┌──┴───┐
│  teams  │─────────────────────────────────────▶│      │
└─────────┘                                      │      │
     │ 1                                         │      │
     │                                           └──────┘
     │ *
┌─────────┐
│ players │
└─────────┘
```

| Table | Notable columns | Notes |
| ----- | --------------- | ----- |
| `leagues` | `external_id` (uniq), `code` (uniq), `name`, `country`, `emblem_url`, `last_synced_at` | One per competition |
| `seasons` | `league_id`, `year` (uniq per league, e.g. `"2025/26"`), `start_date`, `end_date`, `current` | Exactly one `current` per league |
| `teams` | `league_id`, `external_id` (uniq), `name`, `short_name`, `tla`, `crest_url`, `venue`, `founded`, `last_synced_at` | Belongs to a league |
| `players` | `team_id`, `external_id` (uniq), `name`, `position`, `date_of_birth`, `nationality` | Belongs to a team; `age` derived |
| `standings` | `season_id`, `team_id` (uniq pair), `position`, `played`, `won`, `draw`, `lost`, `points`, `goals_for`, `goals_against` | One row per team per season |

External IDs come from football-data.org and are how upserts stay idempotent across syncs.

---

## Sync flow

Triggered by `bin/rails 'sync:all[PL]'` (or several codes space-separated). For each competition code:

1. **`Sync::Leagues`** — fetch `/v4/competitions/:code`, upsert the league row, and upsert its `currentSeason` (marking it `current: true` and demoting any prior current season).
2. **`Sync::Teams`** — fetch `/v4/competitions/:code/teams` and `upsert_all` the team rows for that league.
3. **`Sync::Players`** — for each team, fetch `/v4/teams/:id` and `upsert_all` the squad. Sleeps 7 s between teams to stay under the 10 req/min free tier.
4. **`Sync::Standings`** — fetch `/v4/competitions/:code/standings`, take the `TOTAL` table, upsert one `standings` row per (`season`, `team`).

All services inherit from `Sync::Base`, which injects a `FootballDataClient` and exposes `Sync::Whatever.call(...)`.

### Failure handling

`FootballDataClient` raises typed errors that the rake task catches per-league and per-team:

| Error | Cause | Rake behaviour |
| ----- | ----- | -------------- |
| `RateLimitError` | HTTP 429 after Faraday retries | Skip the rest of the league, continue with the next code |
| `TimeoutError` | `Faraday::TimeoutError` | Skip the league, continue |
| `ConnectionError` | `Faraday::ConnectionFailed` (DNS, refused, etc.) | Skip the league, continue |
| `NotFoundError` | HTTP 404 (bad competition code) | Skip the league, continue |
| `Error` | Any other non-2xx | Skip the league, continue |

A failed squad fetch for one team only skips that team — the rest of the league still syncs. After the task finishes, a non-empty failure list is printed to stderr and the task exits non-zero, so cron/CI runs are picked up as failed.

---

## Testing

```bash
bundle exec rspec                                    # full suite
bundle exec rspec spec/requests                      # API request specs
bundle exec rspec spec/services/sync                 # sync service specs
```

WebMock blocks real HTTP in tests; fixtures live under `spec/fixtures/api/`. FactoryBot definitions live under `spec/factories/`.

## Linting and security

```bash
bundle exec rubocop                # rails-omakase ruleset
bundle exec brakeman               # static security analysis
bundle exec bundler-audit check    # known CVEs in gems
```
