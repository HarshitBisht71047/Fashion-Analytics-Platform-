# Fashion Analytics Platform — kshastra

An end-to-end analytics pipeline built around **kshastra**, a modeled D2C fashion brand: mass-premium youth fashion, Shopify-led sales, and performance-marketing-driven growth. The project takes raw operational data through cleaning, warehousing, SQL analysis, statistical modeling, and a Power BI dashboard — the kind of stack a real e-commerce analytics team would run.

## Brand snapshot

kshastra targets teens-to-college-age shoppers in India, sits alongside brands like Westside, Bonkers, and Snitch, and sells almost entirely through its own website. Key operating numbers modeled in this dataset:

| Metric | Value |
|---|---|
| AOV | ₹1,800 – ₹3,500 |
| Gross margin | 55–65% |
| Return rate | ~35% |
| Repeat purchase rate | ~14% |
| Blended CAC | ~₹650–700 |
| Top channel | Meta Ads (45–50% of spend) |

Demand spikes around three annual "Drop" dates (Jan 30, Apr 15, Oct 19) and festival periods, which shows up throughout the orders and marketing data.

## Pipeline

```
archive/                 raw exports (orders, line items, customers, inventory,
                          purchase orders, Meta Ads, website sessions/daily)
        │
        ▼
notebooks/01_data_cleaning.ipynb      type fixes, dedup, outlier checks,
                                       missing-value investigation
        │
        ▼
cleaned_data/             cleaned CSVs, ready for warehousing/analysis
        │
        ▼
notebooks/data_to_ssml_fixed.ipynb    loads cleaned data into a local SQL Server
                                       warehouse (kshastra_dw) via pyodbc
        │
        ▼
sql_queries/*.sql         revenue, product, customer, marketing, funnel and
                           inventory analysis against a star schema
                           (FactOrders, DimDate, ...)
        │
        ├── notebooks/RFM_segmentation.ipynb   RFM + CLV customer segmentation
        │                                      → cleaned_data/rfm_clv_segments.csv
        │
        └── notebooks/03_forecasting.ipynb     Prophet revenue/order forecasting
                                                → cleaned_data/*_forecast.csv
        │
        ▼
kshastra.pbix              Power BI dashboard tying the above together
```

## Repository structure

| Path | Contents |
|---|---|
| [`archive/`](archive) | Raw synthetic source data (customers, orders, order line items, inventory snapshots, Meta Ads campaigns, purchase orders, SKU catalog, website sessions/daily) |
| [`cleaned_data/`](cleaned_data) | Cleaned datasets, RFM/CLV segments, and forecast outputs used downstream |
| [`notebooks/`](notebooks) | Data cleaning, SQL Server warehouse load, RFM segmentation, and Prophet forecasting notebooks |
| [`sql_queries/`](sql_queries) | Analysis SQL against the warehouse: revenue, product, customer, marketing, funnel, inventory |
| [`kshastra.pbix`](kshastra.pbix) | Power BI dashboard (open with Power BI Desktop) |

## Analysis areas

- **Revenue** — yearly/monthly/quarterly trends, day-of-week performance, MoM growth
- **Product** — SKU/category performance, power-law revenue concentration
- **Customer** — RFM segmentation, CLV, repeat-purchase behavior
- **Marketing** — channel spend, CAC, ROAS, campaign performance around Drops/festivals
- **Funnel** — session → cart → checkout → purchase conversion
- **Inventory** — stock levels, dead stock, purchase order lead times

## Tech stack

- **Python** (pandas, numpy, prophet, matplotlib) for cleaning, segmentation, and forecasting
- **SQL Server** as the analytical warehouse (star schema), queried via T-SQL
- **Power BI** for the final dashboard

## Setup

1. Create a Python environment and install: `pandas`, `numpy`, `prophet`, `matplotlib`, `pyodbc`.
2. Run `notebooks/01_data_cleaning.ipynb` to regenerate `cleaned_data/` from `archive/`.
3. Run `notebooks/data_to_ssml_fixed.ipynb` to load cleaned data into a local SQL Server instance (`kshastra_dw`), then run the scripts in `sql_queries/`.
4. Run `notebooks/RFM_segmentation.ipynb` and `notebooks/03_forecasting.ipynb` to regenerate segments and forecasts.
5. Open `kshastra.pbix` in Power BI Desktop to explore the dashboard.
