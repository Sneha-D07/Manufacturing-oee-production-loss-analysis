# Manufacturing OEE & Production Loss Analysis

## Project Overview

This project analyses manufacturing production data to evaluate Overall Equipment Effectiveness (OEE), identify production losses, investigate downtime and quality issues, and provide actionable recommendations for improving manufacturing performance.

The analysis covers March 3–28, 2025, using Excel, MySQL and Power BI.

## Business Problem

Manufacturing operations can experience production losses due to machine breakdowns, material shortages, changeovers, reduced machine performance and defective products.

The objective of this project is to identify where production losses occur, understand the factors contributing to inefficiency, and provide management with data-driven recommendations.

## Project Objectives

- Evaluate overall manufacturing performance using OEE.
- Identify machines with high downtime and production losses.
- Analyse scrap rates and quality performance.
- Compare performance across Morning, Afternoon and Night shifts.
- Identify major downtime categories.
- Provide actionable recommendations to management.

## Tools & Technologies

- **Excel:** Data inspection and preparation.
- **MySQL:** Data validation, SQL queries and business analysis.
- **Power BI:** Interactive dashboard development and data visualisation.
- **DAX:** KPI calculations and performance measures.

## Project Workflow

1. Data collection and inspection.
2. Data validation and quality checks.
3. SQL-based exploratory and business analysis.
4. Data modelling and DAX measure creation.
5. Interactive Power BI dashboard development.
6. Business findings and management recommendations.

## Power BI Dashboard

The dashboard contains four pages:

1. **Executive Overview** – Overall manufacturing performance and key KPIs.
2. **Production Loss Analysis** – Machine performance, downtime and scrap analysis.
3. **Shift & Trend Analysis** – Shift comparisons and production trends.
4. **Management Action & Recommendations** – Key findings and improvement priorities.

## Key Business Findings

- Overall OEE was **66.66%**.
- PR-13 recorded the highest machine downtime at **5,797 minutes**.
- PR-95 recorded the highest machine-level scrap rate at **3.71%**.
- Night shift recorded the lowest OEE at **65.01%**.
- PR-55 Morning shift showed material waiting as its largest downtime category.
- Overall scrap rate was **3.11%**.

## Management Recommendations

- Review preventive maintenance and recurring breakdowns for PR-13.
- Investigate quality-control processes and scrap patterns for PR-95.
- Investigate performance losses and operating conditions during the Night shift.
- Improve material replenishment and shift-start readiness for PR-55 Morning shift.

## Repository Structure

- `excel/` – Source dataset files and documentation.
- `sql/` – Data validation and manufacturing analysis SQL scripts.
- `powerbi/` – Power BI dashboard and documentation.
-   - [View Power BI Dashboard & Screenshots](powerbi/)

## Conclusion

This project demonstrates how Excel, MySQL and Power BI can be used together to transform manufacturing data into meaningful business insights, identify operational inefficiencies and support data-driven management decisions.
