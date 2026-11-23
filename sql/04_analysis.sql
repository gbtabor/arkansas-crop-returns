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