# Reading Crime Trends | MySQL & Excel

I analysed 2,692 street-level police records across 98 Reading areas
to see how recorded incident counts changed from January to February 2025.

## Main finding

February had 90 fewer records than January, a 6.5% decrease. However,
the average per calendar day rose from 44.87 to 46.46 because February
was shorter. Counts fell in 51 areas, rose in 40, and stayed the same
in seven.

## How I analysed the data

I checked the MySQL import totals against the original CSVs, filtered
to records whose LSOA name began with `Reading `, and compared counts
by month, area, and crime category. I used Excel to present the results.

This is a two-month comparison of recorded incidents. The daily
averages account for month length.

- [Dashboard preview (PDF)](Reading_Crime_Dashboard.pdf)
- [Excel workbook](Reading_Crime_Dashboard.xlsx)
- [MySQL analysis queries](analysis.sql)

The queries assume the two monthly CSVs have been imported into
`reading_crime.crime_raw` using their original column headings.

Source: [Police.uk open data](https://data.police.uk/data/),
Thames Valley Police street-level CSVs, January and February 2025.
