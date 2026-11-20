"""Pull Arkansas yield and price data from the NASS Quick Stats API.

Saves the results exactly as NASS returns them to data/raw/nass_ar_raw.csv.
All cleaning happens later in SQL, so this file is never edited by hand.

Run from the project folder:
    python scripts/pull_nass.py
"""
from pathlib import Path

import pandas as pd
import requests

PROJECT_ROOT = Path(__file__).resolve().parent.parent
OUTPUT_FILE = PROJECT_ROOT / "data" / "raw" / "nass_ar_raw.csv"
API_URL = "https://quickstats.nass.usda.gov/api/api_GET/"

CROPS = ["CORN", "SOYBEANS", "RICE", "COTTON"]
STATS = ["YIELD", "PRICE RECEIVED"]
START_YEAR = 2015
END_YEAR = 2025


def load_api_key():
    """Read the API key from the .env file so it never appears in the code."""
    env_file = PROJECT_ROOT / ".env"
    for line in env_file.read_text(encoding="utf-8-sig").splitlines():
        if line.startswith("NASS_API_KEY="):
            return line.split("=", 1)[1].strip().strip('"')
    raise RuntimeError("NASS_API_KEY not found in .env")


def pull(api_key, crop, stat):
    """Request one crop + statistic for Arkansas. Returns a list of rows."""
    params = {
        "key": api_key,
        "source_desc": "SURVEY",
        "commodity_desc": crop,
        "statisticcat_desc": stat,
        "agg_level_desc": "STATE",
        "state_alpha": "AR",
        "year__GE": START_YEAR,
        "year__LE": END_YEAR,
        "format": "JSON",
    }
    response = requests.get(API_URL, params=params, timeout=60)

    # NASS answers 400 when a query matches no rows, so treat that as empty.
    if response.status_code == 400:
        print(f"  {crop} / {stat}: no data ({response.text[:100]})")
        return []
    response.raise_for_status()
    return response.json()["data"]


def main():
    api_key = load_api_key()
    all_rows = []

    for crop in CROPS:
        for stat in STATS:
            rows = pull(api_key, crop, stat)
            print(f"  {crop} / {stat}: {len(rows)} rows")
            all_rows.extend(rows)

    df = pd.DataFrame(all_rows)
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(OUTPUT_FILE, index=False)
    print(f"\nSaved {len(df)} rows to {OUTPUT_FILE}")


if __name__ == "__main__":
    main()
