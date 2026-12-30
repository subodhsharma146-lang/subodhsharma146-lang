# Karnataka MCA Company Master Data — Power BI Starter

Power BI starter assets for analyzing company registrations, status, industry, and registered capital in Karnataka.

## Data source

- Dataset: [Registrars of Companies (RoC)-wise Company Master Data](https://www.data.gov.in/resource/registrars-companies-roc-wise-company-master-data)
- Provider: Ministry of Corporate Affairs, Government of India
- Download the CSV from the official resource page and select Karnataka.
- The raw CSV is intentionally not committed; the supplied file is approximately 77 MB.
- The supplied CSV has 263,366 rows and 16 columns. Parsed registration dates run from 1882 to 2026; 2026 is partial.

The resource metadata note says data is through 3 November 2023, while the supplied file contains 2025 and 2026 registrations. Verify date coverage on refresh.

## Power BI setup

1. In Power BI Desktop, create a blank report and open **Transform data**.
2. Create a **Blank Query**, open **Advanced Editor**, and paste [`MCA_Companies.pq`](./MCA_Companies.pq).
3. Set `CsvPath` near the top of the query to the downloaded Karnataka CSV path. Rename the query **MCA Companies** and apply it.
4. Add the measures and `Calendar` calculated table from [`Measures.dax`](./Measures.dax). Mark `Calendar[Date]` as the date table and relate it to `MCA Companies[Registration Date]`.
5. Save the finished report as a `.pbix` from Power BI Desktop.

The query filters to Karnataka, converts dates and capital fields, removes registered-office addresses, and turns placeholder dates into null. Rows with missing state or CIN are excluded; date-null rows remain in non-date totals.

## Suggested visuals

- KPI cards: companies, active companies, paid-up capital (INR Cr), capital utilization.
- Line chart: registrations by year.
- Column chart: registrations by industry.
- Donut chart: company status.
- Bar chart: paid-up capital by company class.
- Slicers: year, status, company class, industry.

This is a corporate registry and capitalization dashboard, not a revenue, profit, or expense report. Authorized and paid-up capital are registered capital values, not sales or income.

## Data quality

The supplied file has two malformed/incomplete rows and placeholder or missing registration dates. The Power Query source filters out rows without Karnataka state and a non-empty CIN; unparseable and pre-1800 dates become null. Capital totals ignore missing values.
