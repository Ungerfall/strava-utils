---
name: strava-infographic-today-group
description: Generate a WhatsApp-ready group ride infographic from today's Strava activity
---

# strava-infographic-today-group

Generate a WhatsApp-ready group ride infographic from a Strava ride activity.

Use the request or invocation arguments supplied by the agent environment.
- `--activity ID` (optional) — Strava activity ID to use as the reference route entry point; date is inferred from the activity
- `--riders ID1,ID2,...` (optional) — comma-separated Strava athlete IDs for the group, e.g. `12345678,23456789,34567890`
- `--photo` (optional) — add a dashed group photo section at the bottom

## One-time setup

Run setup and workflow commands from the repository's `infographic-group` directory. Examples use `python`; substitute the Python command available in the environment, such as `python3` or `py -3`.

### 1 — Install dependencies
```bash
python -m pip install -r requirements.txt
python -m playwright install chromium
```

### 2 — Save Strava session (enables auto rider-matching)
```bash
python strava_scraper.py --save-session
```

A browser window opens. Log in to Strava normally; the session is saved automatically once you reach the dashboard and reused on every run.

### 3 — Find rider IDs
```bash
python infographic.py --fetch-riders
```
Then open each rider's profile at `strava.com/athletes/XXXXXXXX` — the number in the URL is their ID.

## Workflow

### Generate the infographic
```bash
python infographic.py --riders ID1,ID2,ID3 [--date YYYY-MM-DD] [--photo-placeholder]
```

Use `--activity` to pin a specific activity instead of looking up today's ride:
```bash
python infographic.py --activity 18804775758 --riders ID1,ID2,ID3
```

## Arguments
| Flag | Description |
|------|-------------|
| `--activity ID` | Any athlete's activity ID as the entry point — not just yours. Date is inferred from the activity. Falls back to browser session if not accessible via OAuth. |
| `--fetch-riders` | Print instructions for finding rider IDs |
| `--riders ID1,ID2,...` | Comma-separated Strava athlete IDs for the group (up to 5) |
| `--photo-placeholder` | Add a dashed group photo placeholder section at the bottom |
| `--output PATH` | Output file path or directory. If a directory is given, the filename is auto-constructed as `group_ride_YYYYMMDD_ACTIVITYID.png` using the activity's actual date. |

## How rider matching works

When `--riders` is given, the scraper automatically:
1. Navigates to each rider's Strava profile (using the saved session)
2. Finds their activities on the same date
3. Computes GPS overlap (50% threshold) to confirm they did the same route
4. Fetches their cadence/power/HR streams if the route matches
5. Caches results in `strava_cache.db` so re-runs are instant

If no session file exists, riders are still shown with their profile photos but without performance charts.

## Output
Defaults to `group_ride_YYYYMMDD_ACTIVITYID.png` in the working dir, using the activity's actual date.
Pass `--output ../output/` (a directory) to save there with the auto-constructed filename.

## Steps to follow
1. Run from the repository's `infographic-group` directory.
2. Build the command:
   - If an activity ID is supplied: include `--activity ID`
   - If rider IDs are supplied: include `--riders ID1,ID2,...`
   - If rider IDs are omitted: run without `--riders` in solo mode; otherwise ask for the rider IDs
   - If the photo option is requested: append `--photo-placeholder`
   - Always append `--output ../output/` so finished infographics land in the repo output dir with the correct date in the filename
3. Run the resulting command
4. Report the output path

**Examples** (run from `infographic-group`)
- Activity and riders → `python infographic.py --activity 18804775758 --riders 12345678,23456789 --output ../output/`
- Riders only → `python infographic.py --riders 12345678,23456789,34567890 --output ../output/`
- Include a photo placeholder → `python infographic.py --activity 18804775758 --riders 12345678 --photo-placeholder --output ../output/`
- Solo mode → `python infographic.py --output ../output/`

## Troubleshooting
- **"Strava token expired"** → Reauthorize the Strava connection using the configured OAuth integration
- **"No ride activity found"** → No Ride on that date; check the date or Strava app
- **Riders show colored circles instead of photos** → Their Strava profile is private, or wrong ID
- **Missing map tiles** → Network issue fetching OSM tiles
- **No performance charts** → No cadence/HR data in streams, or no route match found for riders
- **Session expired** → Re-run `python strava_scraper.py --save-session`

## Running tests
```bash
python -m pytest tests/ -v
```
