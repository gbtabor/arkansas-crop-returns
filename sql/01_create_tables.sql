-- Creates the raw tables that hold my NASS and ERS data as downloaded

-- Make a "raw" schema (folder) for the raw tables, unless it already exists

CREATE SCHEMA IF NOT EXISTS raw;

-- Drop the ERS table if it exists, so this file can be rerun safely
DROP TABLE IF EXISTS raw.ers;

-- Create a "raw" table that contains ERS data
CREATE TABLE raw.ers (
      commodity TEXT
    , category TEXT
    , item TEXT
    , units TEXT
    , size TEXT
    , region TEXT
    , country TEXT
    , year TEXT
    , value TEXT
    , survey_base_year TEXT
)
;

-- Drop the NASS table if it exists, so this file can be rerun safely
DROP TABLE IF EXISTS raw.nass;

-- Create a "raw" table that contains NASS data
CREATE TABLE raw.nass (
      county_ansi TEXT
    , value TEXT
    , domain_desc TEXT
    , load_time TEXT
    , unit_desc TEXT
    , week_ending TEXT
    , state_fips_code TEXT
    , zip_5 TEXT
    , cv_pct TEXT
    , reference_period_desc TEXT
    , domaincat_desc TEXT
    , freq_desc TEXT
    , sector_desc TEXT
    , class_desc TEXT
    , watershed_code TEXT
    , state_name TEXT
    , region_desc TEXT
    , asd_code TEXT
    , agg_level_desc TEXT
    , end_code TEXT
    , commodity_desc TEXT
    , short_desc TEXT
    , year TEXT
    , asd_desc TEXT
    , state_alpha TEXT
    , begin_code TEXT
    , util_practice_desc TEXT
    , group_desc TEXT
    , location_desc TEXT
    , prodn_practice_desc TEXT
    , congr_district_code TEXT
    , state_ansi TEXT
    , source_desc TEXT
    , country_name TEXT
    , county_code TEXT
    , county_name TEXT
    , watershed_desc TEXT
    , statisticcat_desc TEXT
    , country_code TEXT
)
;