# Major League Standings

MLB division and wild card standings for Tidbyt — team logos, win-loss records, and games back across two rotating pages.

Fork this repo, add your Tidbyt credentials and preferred division as GitHub variables, and a scheduled workflow keeps your device updated. No Tidbyt app store required.

## What it shows

Each page displays up to three teams with:

| Column | Example |
|--------|---------|
| **Team** | Logo + abbreviation (e.g. NYY) |
| **Record** | Win-loss (e.g. 70-34) |
| **GB** | Games back, or `-` for the leader |

The header shows the selected division in yellow (e.g. `AL EAST`, `NL WILD`).

| Page | Division (5 teams) | Wild card (6 teams) |
|------|--------------------|---------------------|
| **Page 1** | 1st – 3rd place | 1st – 3rd |
| **Page 2** | 4th – 5th place | 4th – 6th |

Pages rotate every 5 seconds by default.

Default division is **AL East** (`DIVISION=al_east`).

---

## Setup guide

### Step 1: Fork this repository

1. Click **Fork** at the top of this GitHub page.
2. Go to the **Actions** tab in your fork.
3. If GitHub asks, click **I understand my workflows, go ahead and enable them**.

### Step 2: Get your Tidbyt device ID and API key

1. Open the **Tidbyt** app on your phone.
2. Tap your device → **Settings** (gear icon) → **Get API key**.
3. Save:
   - **API key** → `TIDBYT_API_TOKEN` (secret)
   - **Device ID** → `TIDBYT_DEVICE_ID` (variable)

Never commit your API key to the repo.

### Step 3: Pick your division

| Division | Variable value |
|----------|----------------|
| AL East | `al_east` |
| AL Central | `al_central` |
| AL West | `al_west` |
| NL East | `nl_east` |
| NL Central | `nl_central` |
| NL West | `nl_west` |
| AL Wild Card | `al_wildcard` |
| NL Wild Card | `nl_wildcard` |

Validate a value:

```bash
chmod +x scripts/resolve-division.sh
./scripts/resolve-division.sh al_east
```

### Step 4: Add GitHub secrets and variables

In **your fork**: **Settings → Secrets and variables → Actions**

#### Secret (required)

| Name | Value |
|------|-------|
| `TIDBYT_API_TOKEN` | Your Tidbyt API key |

#### Variables (required + optional)

| Name | Required | Default | Description |
|------|----------|---------|-------------|
| `TIDBYT_DEVICE_ID` | Yes | — | Your Tidbyt device ID |
| `DIVISION` | No | `al_east` | Division or wild card to display |
| `ROTATION_SPEED` | No | `5` | Seconds per page |
| `TIMEZONE` | No | `America/Vancouver` | Timezone for season year |
| `TIDBYT_INSTALLATION_ID` | No | `MajorLeagueStandings` | Installation name on device |

### Step 5: Run the workflow

1. Go to **Actions → Push Major League Standings to Tidbyt**.
2. Click **Run workflow**.
3. Check your Tidbyt — standings should appear within a minute.

After that, the workflow runs hourly on the cron schedule.

---

## Local development

### Prerequisites

- [Pixlet](https://github.com/tidbyt/pixlet) v0.34.0 or later

### Render locally

```bash
cp .env.example .env
# Edit .env with your values (TIDBYT_API_TOKEN optional for render-only)

pixlet render major_league_standings.star division=al_east rotation_speed=5 -o major_league_standings.webp
pixlet serve major_league_standings.webp
```

Open the URL Pixlet prints to preview the animation in your browser.

### Push to your device

```bash
chmod +x push.sh
./push.sh
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| **"No standings" on device** | Early in the season the MLB API may have limited data. Try again once games have been played. |
| **Wrong division** | Check the `DIVISION` repository variable matches one of the values in the table above. |
| **Workflow fails on secrets** | Ensure `TIDBYT_API_TOKEN` is set as a **secret**, not a variable. |
| **Stale data** | Standings cache for 5 minutes. The hourly cron will refresh; run workflow manually to force an update. |

---

## Files

| File | Purpose |
|------|---------|
| `major_league_standings.star` | Pixlet app — fetches MLB standings and renders pages |
| `manifest.yaml` | Tidbyt app metadata |
| `push.sh` | Render and push to your Tidbyt |
| `.github/workflows/push.yml` | Hourly GitHub Actions deployment |
| `scripts/resolve-division.sh` | Validate division config values |
| `.env.example` | Local config template |

---

## Data source

Standings come from the [MLB Stats API](https://statsapi.mlb.com/) (`statsapi.mlb.com/api/v1/standings`). Team logos are fetched from MLB Static and ESPN CDN, matching [Major League Byts](https://github.com/svickars/MajorLeagueByts).

---

## License

MIT
