-- Builds the analysis tables: net return per acre and (later) risk and attribution

-- Make an "analysis" schema for results calculated from the clean data
CREATE SCHEMA IF NOT EXISTS analysis;

-- Drop the returns table if it already exists, so this file can be rerun
DROP TABLE IF EXISTS analysis.returns;

-- Revenue (yield × price) and net return (revenue − operating cost) per acre, by crop and year
CREATE TABLE analysis.returns AS 
SELECT 
      y.year
	  , y.crop
	  , y.yield
	  , p.price
	  , c.operating_cost
	  , ROUND(y.yield * p.price, 2) AS revenue_per_acre
	  , ROUND(y.yield * p.price - c.operating_cost, 2) AS net_return_per_acre
FROM clean.yields AS y
JOIN clean.prices AS p
	ON  y.crop = p.crop
	AND y.year = p.year
JOIN clean.costs AS c
	ON  y.crop = c.crop
	AND y.year = c.year
ORDER BY y.crop, y.year;

-- Drop the risk table if it already exists, so this file can be rerun
DROP TABLE IF EXISTS analysis.risk;

--  Risk summary by crop across 2015–2025: average net return, std dev, CV (std dev ÷ average),
-- worst and best year, and number of years that lost money
CREATE TABLE analysis.risk AS
SELECT
      crop
    , ROUND(AVG(net_return_per_acre), 2) AS avg_return
    , ROUND(STDDEV(net_return_per_acre), 2) AS std_dev
    , ROUND(MIN(net_return_per_acre), 2) AS worst_year
    , ROUND(MAX(net_return_per_acre), 2) AS best_year
	, ROUND(STDDEV(net_return_per_acre) / AVG(net_return_per_acre), 2) AS cv
	, SUM(CASE WHEN net_return_per_acre < 0 THEN 1 ELSE 0 END) AS losing_years
FROM analysis.returns
GROUP BY crop;

-- Drop the attribution table if it already exists, so this file can be rerun

DROP TABLE IF EXISTS analysis.attribution;

-- Splits each year's revenue change into yield (weather) and price (market) effects, midpoint method

CREATE TABLE analysis.attribution AS
WITH LAGGED AS (
SELECT
      crop
    , year
    , yield
	, price
    , LAG(yield) OVER (PARTITION BY crop ORDER BY year) AS prev_yield
	, LAG(price) OVER (PARTITION BY crop ORDER BY year) AS prev_price
FROM analysis.returns)

SELECT 
	  crop
    , year
    , yield
	, price
	, ROUND((yield - prev_yield) * (price + prev_price) / 2, 2) AS yield_effect
	, ROUND((price - prev_price) * (yield + prev_yield) / 2, 2) AS price_effect
	, ROUND(yield * price - prev_yield * prev_price, 2) AS revenue_change
FROM lagged
ORDER BY crop, year;
