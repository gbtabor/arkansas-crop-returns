-- Creates the clean tables that hold NASS and ERS data that we have cleaned

--Make a 'clean' schema (folder) for our data, unless it already exists
CREATE SCHEMA IF NOT EXISTS clean;

--Drops the nass clean data table if it already exists
DROP TABLE IF EXISTS clean.yields;

--Creates a clean table for our yield data
CREATE TABLE clean.yields AS
SELECT 
    year::INTEGER AS year
  , commodity_desc AS crop
  , REPLACE(value, ',', '')::NUMERIC AS yield
  , unit_desc AS unit
FROM raw.nass
WHERE reference_period_desc = 'YEAR'
	AND short_desc IN (
		'CORN, GRAIN - YIELD, MEASURED IN BU / ACRE',
		'SOYBEANS - YIELD, MEASURED IN BU / ACRE',
		'RICE - YIELD, MEASURED IN LB / ACRE',
		'COTTON, UPLAND - YIELD, MEASURED IN LB / ACRE'
	)
	AND year::INTEGER BETWEEN 2015 AND 2025;
