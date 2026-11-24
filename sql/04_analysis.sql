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


-- Drop the corn sensitivity table if it already exists, so this file can be rerun
DROP TABLE IF EXISTS analysis.corn_sensitivity;

-- Corn sensitivity check: ERS has no Delta region for corn, so corn uses U.S. average costs,
-- which likely understate Delta (mostly irrigated) corn costs. To estimate a Delta corn cost,
-- apply the gap between Delta and U.S. soybean costs to corn two ways:
--   dollar_adj: subtract the soybean dollar gap (Delta cost - U.S. cost) from corn's net return
--   pct_adj:    scale corn's cost by the soybean cost ratio (Delta cost / U.S. cost)
-- Together these give a range for corn's true net return per acre.
CREATE TABLE analysis.corn_sensitivity AS
WITH soy_delta AS (
SELECT 
  year::INTEGER AS year
, value::NUMERIC AS soy_delta_cost
FROM raw.ers
WHERE commodity = 'Soybean'
	AND region = 'Mississippi Portal'
	AND item = 'Total, operating costs'
	AND year::INTEGER BETWEEN 2015 AND 2025),

soy_us AS (
SELECT 
  year::INTEGER AS year
, value::NUMERIC AS soy_us_cost
FROM raw.ers
WHERE commodity = 'Soybean'
	AND region = 'U.S. total'
	AND item = 'Total, operating costs'
	AND year::INTEGER BETWEEN 2015 AND 2025)

SELECT 
	  r.year
	, r.net_return_per_acre AS corn_return_us_cost
	, ROUND(r.net_return_per_acre - (d.soy_delta_cost - u.soy_us_cost), 2) AS corn_return_dollar_adj
	, ROUND(r.revenue_per_acre - r.operating_cost * d.soy_delta_cost / u.soy_us_cost, 2) AS corn_return_pct_adj
FROM analysis.returns AS r
JOIN soy_delta AS d
 ON r.year = d.year
JOIN soy_us AS u
 ON r.year = u.year
WHERE r.crop = 'CORN'
ORDER BY r.year;