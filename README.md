# Restaurant Sales Warehouse

📅 **Fall 2025** (warehouse design, class project) · **December 2026** (sample data, queries and charts)

A SQL Server data warehouse for a restaurant chain, with queries that answer six everyday business questions: what sells, what makes money, and where service slips.

![Monthly revenue](images/monthly_revenue.png)

**The data is synthetic.** A script creates 60,000 sales across 8 stores over 18 months, so the numbers show how the warehouse works, not how a real restaurant performed.

## Questions and answers

| Question | Answer in this data | SQL used |
|---|---|---|
| [Is revenue growing?](queries/01_monthly_growth.sql) | Yes. June 2025 was 18.6% above June 2024 | `LAG`, running total |
| [Which store leads each region?](queries/02_store_ranking.sql) | Chicago Loop, Dallas Deep Ellum, Seattle Capitol Hill | `RANK`, share of total |
| [Which items make the most profit?](queries/03_menu_profit.sql) | Pepperoni Pizza is first. Salmon Plate is 5th in revenue but only 10th in profit | Two rankings compared |
| [Are members worth more?](queries/04_member_value.sql) | Yes. About $450 each vs. $155 for non-members | `COUNT(DISTINCT)` |
| [Where is delivery slipping?](queries/05_delivery_quality.sql) | Deep Ellum. 34.5% of deliveries take over 45 minutes and 9.7% are wrong | Conditional averages |
| [When is each store busiest?](queries/06_busy_hours.sql) | Noon, 6 PM and 7 PM | `ROW_NUMBER`, top 3 per group |

The full results are in [`results/`](results).

## Design

One fact table holds the sales. Five dimension tables describe them.

```mermaid
erDiagram
    DimDate ||--o{ FactSales : "when (day)"
    DimTime ||--o{ FactSales : "when (time)"
    DimStore ||--o{ FactSales : where
    DimMenuItem ||--o{ FactSales : what
    DimCustomer |o--o{ FactSales : "who (if known)"
    FactSales {
        bigint SalesID
        int Quantity
        decimal UnitPrice
        decimal TotalAmount
        int DeliveryTimeMin
        bit OrderAccuracyFlag
    }
```

- **One row is one menu item on one order**, so sales can be added up by any dimension.
- **Unknown customers are allowed.** Walk-ins have no customer ID.
- **`TotalAmount` is calculated by the database**, so it can't disagree with quantity and price.

## Run it

You need Docker.

```bash
export SA_PASSWORD='choose-a-strong-password'
scripts/run_all.sh
```

This starts SQL Server 2022, creates the tables, loads the data, runs every query and saves the results. To create the data again, run `python3 scripts/generate_data.py`.

## Built with

SQL Server 2022, T-SQL, Docker, Python (data generator)
