# FreshLoop Power BI Demo

An interactive reporting demo for a food-rescue marketplace. It brings order performance, mobile engagement, and deal availability into one Power BI report. The internal proof of concept was approved after an earlier dashboard exposed friction in navigation, account setup, and reporting data maintenance.

**[Download the Power BI demo](report/FreshLoop-PowerBI-Demo.pbix)** and open it in Power BI Desktop for Windows. The PBIX contains imported sample data and can be explored offline.

## Dashboard previews

### Orders Overview

![Orders Overview showing synthetic order volumes, completed orders, and completion rate over time](docs/orders-overview.png)

### Mobile Activity

![Mobile Activity showing synthetic tracked installs, latest daily active IDs, and daily activity trends](docs/mobile-activity.png)

### Deals Overview

![Deals Overview showing synthetic deal counts, a business slicer, and a deal detail table](docs/dashboard.png)

## What you can explore

| Page | Business question | How to explore it |
| --- | --- | --- |
| Orders Overview | How many orders were placed and completed over time? | Filter by order date, compare total and completed orders, and review completion rate. |
| Mobile Activity | How are installs and active IDs changing over time? | Filter by activity date and compare daily activity with tracked installs. The latest daily active IDs measure uses the last day in the selection. |
| Deals Overview | What has been listed, which businesses supplied it, and which active deals have stock? | Filter by listing date and source business. Check deal status and units in the detail table. Stock reflects the latest available snapshot for each listing. |

## Data flow

```mermaid
flowchart TB
    subgraph Internal[Internal FreshLoop deployment]
        PostHog[PostHog mobile events] --> Supabase[Supabase PostgreSQL]
        Operations[Marketplace orders and deals] --> Supabase
        Supabase --> VNet[Azure VNet data gateway]
        VNet --> Service[Power BI Service]
    end
    subgraph Demo[Standalone portfolio demo]
        CSV[Synthetic CSV snapshots] --> Model[Imported Power BI model]
        CSV --> SQL[DuckDB reporting queries]
        Model --> PBIX[Power BI Desktop report]
    end
```

The **Azure VNet data gateway was part of the internal deployment**. It was configured with the Supabase CA after troubleshooting TLS validation through the PostgreSQL pooler. The demo uses embedded snapshots of the CSVs in this repo. Opening, filtering, and refreshing the demo requires no FreshLoop account or access to Supabase, PostHog, Azure, or Fabric.

## Internal case study evidence

| Validation evidence | What it supports |
| --- | --- |
| **13,960 events** | Event volume used to validate the internal mobile activity reporting. |
| **49 distinct deal IDs** | SQL reconciliation of the internal deals dataset across five source businesses, including checks for missing dates and source business IDs. |

These figures describe the internal project. The downloadable report uses fictional businesses, orders, mobile aggregates, and listings. The internal report file and data extracts are excluded from this repository.

## Run the SQL examples

With the DuckDB CLI installed, start `duckdb` from the repository root and run `.read sql/reporting.sql`. The script reads the three sample CSVs and returns aggregates for the same reporting questions as the demo. Dates in the CSVs are local calendar dates in Sydney.
