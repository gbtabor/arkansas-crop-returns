-- Creates the clean tables that hold NASS and ERS data that we have cleaned

--Make a 'clean' schema (folder) for our data, unless it already exists
CREATE SCHEMA IF NOT EXISTS clean;

--Drops the nass clean yield table if it already exists
DROP TABLE IF EXISTS clean.yields;

--Creates a clean table for our yield data
CREATE TABLE clean.yields AS
SELECT 
    year::INTEGER AS year
  , commodity_desc AS crop
 -- Rice yield comes in lb/acre but rice price is $/cwt, so convert yield to cwt (÷100)
  , CASE 
		WHEN commodity_desc = 'RICE' THEN ROUND(REPLACE(value, ',', '')::NUMERIC / 100, 1)
		  ELSE REPLACE(value, ',', '')::NUMERIC
	END AS yield
  , CASE
  		WHEN commodity_desc = 'RICE' THEN 'CWT / ACRE'
		  ELSE unit_desc 
	END AS unit
FROM raw.nass
WHERE reference_period_desc = 'YEAR'
	AND short_desc IN (
		'CORN, GRAIN - YIELD, MEASURED IN BU / ACRE',
		'SOYBEANS - YIELD, MEASURED IN BU / ACRE',
		'RICE - YIELD, MEASURED IN LB / ACRE',
		'COTTON, UPLAND - YIELD, MEASURED IN LB / ACRE'
	)
	AND year::INTEGER BETWEEN 2015 AND 2025;


--Drops the nass clean price table if it already exists
DROP TABLE IF EXISTS clean.prices;

--Creates a clean table for our price data
CREATE TABLE clean.prices AS
SELECT
    year::INTEGER AS year
 , commodity_desc AS crop
 , unit_desc AS unit
 , REPLACE(value, ',', '')::NUMERIC AS price
FROM raw.nass
WHERE reference_period_desc = 'MARKETING YEAR'
	AND short_desc IN (
		'CORN, GRAIN - PRICE RECEIVED, MEASURED IN $ / BU',
		'SOYBEANS - PRICE RECEIVED, MEASURED IN $ / BU',
		'RICE - PRICE RECEIVED, MEASURED IN $ / CWT',
		'COTTON, UPLAND - PRICE RECEIVED, MEASURED IN $ / LB'
    )
    	AND year::INTEGER BETWEEN 2015 AND 2025;

--Drops the ers clean costs table if it already exists

DROP TABLE IF EXISTS clean.costs;

--Creates a clean table for our cost data

CREATE TABLE clean.costs AS
SELECT 
    year::INTEGER AS year
-- Rename crops to match NASS (e.g. ERS 'Soybean' -> 'SOYBEANS') so they can be joined
  , CASE 
      WHEN commodity = 'Soybean' THEN 'SOYBEANS'
      ELSE UPPER(commodity)
    END AS crop
  , region
  , value::NUMERIC AS operating_cost
FROM raw.ers
  WHERE item = 'Total, operating costs' 
  AND year::INTEGER BETWEEN 2015 AND 2025
  AND (
-- Use the region closest to the Arkansas Delta for each crop
-- (ERS has no Delta region for corn, so corn uses the U.S. total)
         (commodity = 'Corn' AND region = 'U.S. total')
      OR (commodity = 'Soybean' AND region = 'Mississippi Portal')
      OR (commodity = 'Rice' AND region = 'Mississippi River Delta')
      OR (commodity = 'Cotton' AND region = 'Mississippi Portal')
  );
