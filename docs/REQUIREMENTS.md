# Project Requirements

**Project:** US E-commerce Consumer Insights
**Version:** 1.4 (agreed)
**Last updated:** 2026-12-20

## 1. Background

A consumer brand plans to sell online in the US. Before it invests, it wants to understand how US shoppers spend on Amazon: what they buy, when they buy, and which customers are worth the most.

This project uses real purchase histories from 5,027 US Amazon shoppers, mainly from 2018 to 2022, linked to a demographic survey that the same people answered. The survey fields will be confirmed when the survey is loaded and profiled.

All money values are in US dollars.

## 2. Business Questions

1. How did spending per active customer change from 2018 to 2022, and how did it change around the start of COVID-19 (March 2020)?
2. Which product categories grew the fastest between 2018 and 2022 (January to November), and which ones are seasonal?
3. Who are the highest-value customers (RFM segments, using the 12 months to November 2022), and what do they have in common?
4. After a customer's first purchase in a category, how many buy in that category again within 3, 6 and 12 months (category repeat rate)?

Question 4 looks at categories, not at Amazon as a whole: almost every participant buys on Amazon every month, so overall retention says little, while category repeat tells a brand what to expect after a first sale.

This is a descriptive analysis. It shows what changed and when, but it does not prove why. For example, it can show a change in March 2020, but it cannot prove that COVID-19 alone caused it.

## 3. Audience and Decisions

| Audience | Decision this work supports |
| --- | --- |
| Brand leadership | Which categories to launch first |
| Marketing team | Which customer groups to target, and when in the year |
| E-commerce manager | What repeat-purchase level to plan for in each category |

## 4. Scope

**In scope**
- Main source: Open e-commerce 1.0 (Harvard Dataverse, CC0): purchases, survey and field descriptions.
- Benchmark: official US Census Bureau e-commerce statistics, used to compare growth trends only, not totals (the Census covers all US online retail, not one store). The comparison is by quarter or year, because the Census publishes e-commerce figures quarterly. The exact Census table and its terms will be checked before use.
- Analysis window: January 2018 to November 2022 (the last complete month).
- Tools: PostgreSQL, Python (data checks), dbt (data model and tests), Power BI (dashboard).

**Time rules**
- Year-over-year trends use January to November of each year, so every year is compared on the same months.
- Seasonality uses the full years 2018 to 2021, because December (the holiday peak) is incomplete in 2022. 2020 is checked separately, because COVID-19 changed the usual pattern.
- Category repeat cohorts start in 2019 or later. 2018 is used as a look-back year: a customer who already bought the category in 2018 is not counted as a new buyer.
- A cohort is included only if its full follow-up window (3, 6 or 12 months) ends by November 2022.

**Out of scope**
- Profit and margin: the data has no cost information.
- Returns, sales tax and shipping fees: not in the data.
- Purchases after November 2022: data collection ends, so these months are incomplete. They stay in the raw layer but are not used in the analysis.

**Halal policy**
- Removed from all analysis: alcohol, tobacco and smoking products, gambling, adult content, and insurance or protection plans.
- Method: first by category, then by a keyword search on product titles, because some items sit in general categories. Keyword matches are reviewed by hand, because words like "wine" also appear in allowed items (for example, a wine-red shirt).
- These purchases stay only in the raw layer. They are removed from every total, segment, chart and recommendation.
- Each removed category and keyword is listed in the decisions log, with the number of rows and the spend removed.
- A product-level check cannot be complete (some titles are missing). This limit is stated in the README.

## 5. KPIs

Full definitions, including what each one includes and excludes, will be in `docs/METRICS.md`.

- Total spend
- Spend per active customer
- Number of orders
- Average order value (AOV)
- Orders per customer per year
- Category growth (year over year), only for categories above a minimum size, so that very small categories do not show misleading growth
- Share of spend from the top 20% of customers
- Category repeat rate (3, 6 and 12 months)
- RFM segment size and spend

## 6. Deliverables

1. Power BI dashboard (3-4 pages), shared as screenshots, a PDF and a short video.
2. Census benchmark: a comparison of growth trends.
3. One-page executive summary with recommendations and their estimated impact.
4. SQL, Python and dbt code, with automated data tests.
5. Documentation: README (including how AI tools were used), data dictionary (purchases and survey), metric definitions, decisions log, validation log.

## 7. Success Criteria

- Row counts and total spend reconcile at every layer: raw total = clean total + documented exclusions.
- All automated data tests pass.
- Every dashboard number matches the SQL result behind it.
- The dashboard answers all four business questions.
- Each recommendation has an estimated impact, with its assumptions written down.
- Every halal exclusion is logged with its row count and spend.
- No raw data files and no passwords are in the repository.
- Another analyst can rebuild the project from the README steps.
- An outside analyst has reviewed the dashboard before it is published.

## 8. Assumptions and Limitations

Figures in this section come from profiling the raw data on 2026-12-20. Checks on date formats, price and quantity ranges, and duplicates are not finished yet. Figures will be updated after cleaning.

**About the sample**
- **Volunteer sample:** participants chose to share their data, so they may not represent all US shoppers. The Census benchmark checks the trends.
- **Changing panel size:** active customers per year grew from 4,281 (2018) to 4,868 (2022), so trends use spend per active customer, not total spend.
- **Survey answered once:** survey answers describe each person on the survey date and may have been different in earlier years.
- **Privacy:** groups with fewer than 30 customers are not shown on their own in the dashboard, so no one can be singled out.

**About time**
- **Different end dates:** each participant's history stops when they shared their data. A customer who left the study can look like a customer who stopped buying. Recency (RFM) and retention will use November 30, 2022 as the reference date. The method for choosing which customers to include depends on whether the survey has a submission date. This will be decided after the survey is profiled and recorded in the decisions log.
- **First purchase in the data is not the first purchase ever:** the data starts in January 2018. The 2018 look-back year reduces this problem for category cohorts but does not remove it.
- **Prices are nominal:** spend is not adjusted for inflation. Part of the growth in 2021-2022 comes from higher prices, and the dashboard says so.

- **Excluded purchases:** spend figures do not include purchases removed by the halal policy, so they are slightly lower than each participant's full Amazon spend. Census figures include all products, which matters only if excluded spend is large; its share will be reported.

**About the data fields**
- **Spend:** spend for a row = unit price × quantity, as recorded. Very high prices or quantities will be checked during cleaning.
- **No order ID:** each row is one product line. An "order" is all lines from the same customer on the same date. If a customer placed two orders on the same day, they count as one, so AOV may be slightly overstated.
- **Missing categories:** 88,832 rows (5.2% of spend) have no title and no category. They count in spend totals and appear as "Unknown" in category views.
- **Category names may change over time:** Amazon may have renamed some categories between 2018 and 2022. This will be checked during cleaning.
- **Missing state:** 87,812 rows (4.7%) have no shipping state. They are excluded from state-level views only. The shipping state may differ from where the customer lives (for example, gifts).

## 9. Timeline

| Week | Work |
| --- | --- |
| 1 | Load and profile the purchase data |
| 2 | Clean the data, load and profile the survey, apply the halal policy |
| 3 | Build the data model in dbt, with tests |
| 4 | Analysis: trends, categories, RFM, cohorts |
| 5 | Power BI dashboard |
| 6 | Census benchmark, executive summary, documentation |
