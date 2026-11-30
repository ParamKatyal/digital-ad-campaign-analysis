# Digital Ad Campaign Performance & Budget Optimisation

**Tools:** Excel · MySQL · Power BI (DAX)  
**Data:** 1,143 Facebook ads across 3 campaigns ([Kaggle – Clicks Conversion Tracking](https://www.kaggle.com/datasets/loveall/clicks-conversion-tracking))

An end-to-end analysis of a Facebook ad account: cleaning the data in Excel, answering business questions in SQL, and building an interactive 4-page Power BI dashboard with a what-if budget reallocation scenario.

![Overview](Power%20BI/images/page1_overview.png)

---

## Business problem

The company spent **58,705** on Facebook ads and got **1,079 purchases** at an average **cost per purchase (CPA) of 54.41**. The questions were:

1. Which campaigns and audiences convert efficiently, and which waste money?
2. Why is one campaign so much more expensive than the others?
3. If the budget were moved to better audiences, how much cheaper could each purchase get?

---

## Key findings

| # | Finding |
|---|---|
| 1 | **Campaign C took 94.8% of the budget but delivered only 80.8% of purchases.** Its CPA (63.83) is 4× Campaign B's (15.81). |
| 2 | **The problem is conversion, not click cost.** C's clicks cost almost the same as B's (1.54 vs 1.46) but convert 4× worse (2.42% vs 9.22%). |
| 3 | **CPA rises with age:** 30.88 for 30–34 up to 99.76 for 45–49, yet 45–49 receives the most budget (35%). |
| 4 | **Men 30–34 are the cheapest audience (CPA 25.55); women 45–49 the most expensive (CPA 119.94)** while taking 23% of spend. |
| 5 | **25% of spend went to ads that produced zero purchases** (559 of 1,143 ads). |
| 6 | **Only 33% of enquiries became purchases**, a leak after the ad has already done its job. |
| 7 | **Inside Campaign C, the new interest codes (100–114) were 17% cheaper per purchase** than the core codes, but received only 14% of C's budget. |
| 8 | **45% of spend goes to low-converting segments** (Age + Gender + Interest), which produce only 16% of purchases. |

### Recommendation
Moving **50% of the low-tier budget** to high-performing segments would raise purchases from **1,079 to about 1,457 (+35%)** and cut CPA from **54.41 to about 40.29 (−26%)**, with the same total budget.

> This assumes high-performing segments keep their CPA when given more budget. In practice costs rise with scale, so treat −26% as an upper estimate.

---

## Process

### 1. Data cleaning – Excel
- Kept the raw sheet untouched; every cleaned value is a **live formula** pointing at the raw data
- Converted numbers stored as text (`VALUE(TRIM())`), standardised gender (`UPPER(TRIM())`), rounded spend to 2 decimals
- Added `Campaign_Name` (lookup on campaign ID), `Interest_Group` (Core 2–36 / Mid 63–66 / New 100–114) and `Is_View_Through`
- Quality checks: 0 duplicates, 0 blanks, 0 logical errors (clicks > impressions, approved > total conversions)
- **Flagged 71 view-through rows** (purchases with 0 clicks) instead of deleting them

### 2. Business insights – MySQL
`SQL/Insights_P2.sql` answers 18 business questions in three parts:
- **Part A – Basic insights:** overall KPIs, campaign, age, gender and age × gender performance, conversion funnel
- **Part B – Where the business is losing money, and why:** click cost vs conversion, zero-purchase spend, worst interests, enquiry drop-off, view-through impact
- **Part C – Growth and prediction:** new vs core interests, best interests, segment tiering (High / Mid / Low), budget reallocation scenario

Techniques: aggregations with `NULLIF` for safe division, `CASE`, subqueries for share of total, `HAVING` filters, `UNION ALL`, and a summary table for segment tiers.

### 3. Dashboard – Power BI
| Page | What it shows |
|---|---|
| **1. Overview** | 8 KPI cards, spend share vs purchase share by campaign, conversion funnel, campaign table with CPA vs average |
| **2. Audience** | CPA and CVR by age and gender, age × gender matrix, Campaign C new vs core interests, cheapest and most expensive interests |
| **3. Budget Optimisation** | Wasted-spend KPIs, spend vs purchase share by segment tier, segment scatter (spend vs CPA), **what-if slider** for budget reallocation |
| **4. Campaign Detail** | **Drill-through page**: right-click a campaign on Page 1 to see its KPIs, CPA by age and gender, tiers and best/worst interests |

Built with 30+ DAX measures (CTR, CPC, CVR, CPA, share of total, waste, projection), calculated columns for segment CPA and tier, a numeric what-if parameter and synced slicers.

![Audience](Power%20BI/images/page2_audience.png)
![Budget Optimisation](Power%20BI/images/page3_budget.png)

---

## Metrics used

| Metric | Formula | Meaning |
|---|---|---|
| CTR | Clicks ÷ Impressions | How often people click |
| CPC | Spend ÷ Clicks | Cost per click |
| CVR | Purchases ÷ Clicks | How often a click becomes a purchase |
| **CPA** | **Spend ÷ Purchases** | **Cost per purchase – main KPI (lower is better)** |
| Approval rate | Purchases ÷ Enquiries | Share of enquiries that became purchases |

All ratios are calculated from totals (sum first, then divide), never by averaging ad-level ratios.

---

## Repository files

```
digital-ad-campaign-analysis/
├── README.md
├── CASE_STUDY.md                    Full write-up: problem, approach, findings, recommendations
├── Excel/
│   ├── ad_campaign_raw.csv          Original data (1,143 rows, 11 columns)
│   ├── ad_campaign_cleaning.xlsx    Cleaning workbook (live formulas + quality checks)
│   └── Ad_campaign_clean.csv        Cleaned data with helper columns (14 columns)
├── SQL/
│   └── Insights_P2.sql              MySQL analysis – 18 business questions
└── Power BI/
    ├── Ad_Campaign.pbix             Power BI dashboard (open with Power BI Desktop)
    ├── Ad_Campaign.pdf              PDF export of the dashboard
    └── images/                      Dashboard screenshots
```

For the full story behind the numbers, see **[CASE_STUDY.md](CASE_STUDY.md)**.

---

## Limitations
- The data has **no date column**, so no trend analysis over time is possible.
- **Interest categories are anonymised** (codes only), so recommendations are made at code level.
- The data has **no revenue**, so the analysis optimises cost per purchase rather than ROI.
- Spend currency is not stated in the source data.
