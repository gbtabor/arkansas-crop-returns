-- Creates the raw tables that hold my NASS and ERS data as downloaded

-- Make a "raw" schema (folder) for the raw tables, unless it already exists

CREATE SCHEMA IF NOT EXISTS raw;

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