-- Load all four ERS crop cost files (corn, soybeans, rice, cotton) into raw.ers
\copy raw.ers FROM 'C:/Users/b_tab/dev/arkansas-crop-returns/data/raw/CornCostReturn.csv' WITH (FORMAT csv, HEADER true)

\copy raw.ers FROM 'C:/Users/b_tab/dev/arkansas-crop-returns/data/raw/SoybeanCostReturn.csv' WITH (FORMAT csv, HEADER true)

\copy raw.ers FROM 'C:/Users/b_tab/dev/arkansas-crop-returns/data/raw/RiceCostReturn.csv' WITH (FORMAT csv, HEADER true)

\copy raw.ers FROM 'C:/Users/b_tab/dev/arkansas-crop-returns/data/raw/CottonCostReturn.csv' WITH (FORMAT csv, HEADER true)

-- Load NASS data into raw.nass

\copy raw.nass FROM 'C:/Users/b_tab/dev/arkansas-crop-returns/data/raw/nass_ar_raw.csv' WITH (FORMAT csv, HEADER true)

-- COUNT command to make sure the data has loaded in

SELECT COUNT(*) FROM raw.ers;
SELECT COUNT(*) FROM raw.nass;