-- Reading Crime Trends | January-February 2025
-- Data: Thames Valley Police street-level CSVs from data.police.uk
-- Requires both monthly files to be loaded into reading_crime.crime_raw.

-- 1. Validate the import and count the Reading records.
SELECT
    `Month` AS report_month,
    COUNT(*) AS source_rows,
    COUNT(CASE WHEN `LSOA name` LIKE 'Reading %' THEN 1 END) AS reading_rows
FROM reading_crime.crime_raw
WHERE `Month` IN ('2025-01', '2025-02')
GROUP BY `Month`
ORDER BY report_month;

-- 2. Compare monthly totals and averages per calendar day.
WITH monthly_counts AS (
    SELECT
        `Month` AS report_month,
        COUNT(*) AS monthly_records,
        CASE WHEN `Month` = '2025-01' THEN 31 ELSE 28 END AS days_in_month
    FROM reading_crime.crime_raw
    WHERE `LSOA name` LIKE 'Reading %'
      AND `Month` IN ('2025-01', '2025-02')
    GROUP BY `Month`
)
SELECT
    report_month,
    monthly_records,
    days_in_month,
    ROUND(monthly_records / days_in_month, 2) AS records_per_day
FROM monthly_counts
ORDER BY report_month;

-- 3. Compare January and February counts for each Reading area.
SELECT
    `LSOA name` AS area,
    COUNT(CASE WHEN `Month` = '2025-01' THEN 1 END) AS jan_count,
    COUNT(CASE WHEN `Month` = '2025-02' THEN 1 END) AS feb_count,
    COUNT(CASE WHEN `Month` = '2025-02' THEN 1 END)
        - COUNT(CASE WHEN `Month` = '2025-01' THEN 1 END) AS change_count
FROM reading_crime.crime_raw
WHERE `LSOA name` LIKE 'Reading %'
  AND `Month` IN ('2025-01', '2025-02')
GROUP BY `LSOA name`
ORDER BY change_count, area;

-- 4. Count areas by direction of change and reconcile the net change.
WITH area_changes AS (
    SELECT
        `LSOA name` AS area,
        COUNT(CASE WHEN `Month` = '2025-02' THEN 1 END)
            - COUNT(CASE WHEN `Month` = '2025-01' THEN 1 END) AS change_count
    FROM reading_crime.crime_raw
    WHERE `LSOA name` LIKE 'Reading %'
      AND `Month` IN ('2025-01', '2025-02')
    GROUP BY `LSOA name`
)
SELECT
    COUNT(CASE WHEN change_count < 0 THEN 1 END) AS areas_down,
    COUNT(CASE WHEN change_count > 0 THEN 1 END) AS areas_up,
    COUNT(CASE WHEN change_count = 0 THEN 1 END) AS areas_unchanged,
    SUM(CASE WHEN change_count < 0 THEN -change_count ELSE 0 END) AS total_decreases,
    SUM(CASE WHEN change_count > 0 THEN change_count ELSE 0 END) AS total_increases,
    SUM(change_count) AS net_change
FROM area_changes;

-- 5. Compare crime categories and sort the largest decreases first.
SELECT
    `Crime type` AS crime_type,
    COUNT(CASE WHEN `Month` = '2025-01' THEN 1 END) AS jan_count,
    COUNT(CASE WHEN `Month` = '2025-02' THEN 1 END) AS feb_count,
    COUNT(CASE WHEN `Month` = '2025-02' THEN 1 END)
        - COUNT(CASE WHEN `Month` = '2025-01' THEN 1 END) AS change_count
FROM reading_crime.crime_raw
WHERE `LSOA name` LIKE 'Reading %'
  AND `Month` IN ('2025-01', '2025-02')
GROUP BY `Crime type`
ORDER BY change_count, crime_type;