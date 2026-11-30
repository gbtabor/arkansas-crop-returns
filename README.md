# Arkansas Row Crop Returns & Risk (2015-2025)

Combined USDA NASS yield and price data with ERS cost data to compare net return per acre and risk for Arkansas corn, soybeans, rice, and cotton from 2015-2025.

![Dashboard](dashboard/dashboard.png)

## Key Findings
- **Soybeans were the safest crop; cotton was the riskiest.** Soybeans never earned less than $180/acre, while cotton averaged just $131/acre and lost money in 2025.
- **Price, not weather, drove most of the swings.** Rice's 2025 revenue drop was about 95% price. Irrigated Delta yields stayed steady; cotton was the one crop where yield swings mattered.
- **Corn likely paid the most, but its lead is uncertain.** Corn averaged $435/acre using U.S. costs, but adjusted for likely higher Delta costs its lead over soybeans shrinks from $148 to as little as $33.
- **The 2022 cost spike never reversed.** Operating costs rose 40–50% and stayed high, so when prices fell in 2024–2025, margins collapsed.

## Why This Matters
Farmers decide every year how to split acres between crops. This project looks past gross revenue to net return and risk, and separates weather-driven swings (covered by crop insurance) from market-driven swings (managed through marketing and hedging). It's useful for farmers, ag lenders, and anyone evaluating farm profitability.

## Data Sources
- **USDA NASS Quick Stats API:** Arkansas state-level yields and marketing-year average prices
- **USDA ERS Commodity Costs and Returns:** operating costs per acre by region

## How It Works
The pipeline runs in four steps, each in its own SQL file:

1. **Pull:** `scripts/pull_nass.py` pulls NASS data through the API (key stored in an untracked `.env` file)
2. **Load:** raw CSVs load into a `raw` schema in PostgreSQL exactly as downloaded (`01_create_tables.sql`, `02_load_raw.sql`)
3. **Clean:** a `clean` schema filters, converts types, and standardizes units and crop names (`03_clean.sql`)
4. **Analyze:** an `analysis` schema calculates net returns, risk, yield vs. price attribution, and a corn sensitivity check (`04_analysis.sql`)

The dashboard is built in Power BI on top of the analysis tables.

```
arkansas-crop-returns/
├── data/raw/          raw NASS and ERS files
├── scripts/           Python API pull
├── sql/               numbered SQL pipeline (01–04)
└── dashboard/         Power BI file and screenshot
```

## Methods & Assumptions
- **Net return** = (yield × price) − operating costs, per acre. Operating costs only; land, machinery and overhead are excluded.
- **Rice** yield was converted from lb/acre to cwt/acre to match its $/cwt price.
- **Consistent definitions:** all-rice and upland cotton were used so yield, price, and cost describe the same crop.
- **Regions:** ERS costs use the region closest to the Arkansas Delta: Mississippi Portal (soybeans, cotton), Mississippi River Delta (rice), U.S. total (corn, no Delta region available).
- **Risk** is measured with the coefficient of variation (std dev ÷ average), the worst year, and the number of losing years.
- **Yield vs. price attribution** uses the midpoint method so the two effects add up exactly to the total revenue change.
- **Corn sensitivity:** since corn uses U.S. costs, the gap between Delta and U.S. soybean costs was applied to corn two ways (dollar and percent) to estimate a range.

## Limitations
- State-level data hides differences between farms and counties.
- ERS costs are regional survey estimates, not Arkansas-specific actuals.
- 11 years is a small sample, so risk measures are rough.
- Operating costs only; full-cost returns would be lower.

## About Me
I've run my own row crop operation in Southeast Arkansas for 10 years, growing corn, soybeans, and rice. I built this project to look at what drives farm profitability and risk, using SQL, Python, and Power BI. I'm looking for a data-focused analyst role.