# Case Study: Cutting Cost per Purchase in a Facebook Ad Account

## 1. The situation
A company ran **1,143 Facebook ads** across **3 campaigns**, spending **58,705** for **1,079 purchases**. Each purchase cost **54.41** on average (CPA). Management wanted to know where the budget works, where it is wasted, and how much could be saved by moving it.

## 2. The data
- Source: Kaggle "Clicks Conversion Tracking" (anonymised Facebook ad data)
- 1,143 rows, one per ad: campaign, age group, gender, interest code, impressions, clicks, spend, enquiries (`Total_Conversion`) and purchases (`Approved_Conversion`)
- No date column, no revenue, and interest names are hidden (codes only)

## 3. Approach

| Step | Tool | What was done |
|---|---|---|
| Clean | Excel | Live-formula cleaning sheet, campaign names, interest groups, view-through flag, 22 automated quality checks |
| Analyse | MySQL | 18 business questions: performance, root causes, segment tiers, reallocation scenario |
| Present | Power BI | 4-page dashboard with slicers, a what-if budget slider and a campaign drill-through page |

**Main KPI: CPA (cost per purchase).** It combines click cost and conversion into one number the business pays for. Lower is better.

## 4. What the data showed

### 4.1 One campaign takes almost all the money
| Campaign | Spend share | Purchase share | CPA |
|---|---|---|---|
| A | 0.3% | 2.2% | 6.24 |
| B | 4.9% | 17.0% | 15.81 |
| **C** | **94.8%** | **80.8%** | **63.83** |

Campaign C costs 4× more per purchase than B.

### 4.2 The cause is conversion, not click price
C's clicks cost about the same as B's (**1.54 vs 1.46**), but only **2.42%** of C's clicks become purchases, against **9.22%** for B. Bidding less would not fix C. Its targeting and post-click experience need work.

### 4.3 The most expensive age group gets the most budget
| Age | CPA | CVR | Share of spend |
|---|---|---|---|
| 30–34 | 30.88 | 5.21% | 26% |
| 35–39 | 53.68 | 2.92% | 19% |
| 40–44 | 68.17 | 2.20% | 20% |
| 45–49 | **99.76** | 1.50% | **35%** |

Older groups click more but buy less. **Women 45–49** are the costliest audience (**CPA 119.94**, 23% of spend); **men 30–34** the cheapest (**CPA 25.55**).

### 4.4 A quarter of the budget bought nothing
**559 ads (49%)** produced zero purchases and consumed **25.1% of spend**. 87% of that waste sits in Campaign C.

### 4.5 Interested people drop out after enquiring
Only **33%** of enquiries became purchases. Every female segment converts enquiries worse than every male segment.

### 4.6 Campaign C's experiment worked but was underfunded
Interest codes 100–114 were used only in Campaign C. They converted at **CPA 54.28**, **17% cheaper** than the core codes (65.24), but received only **14%** of C's budget.

### 4.7 Segment tiers
Each Age + Gender + Interest combination was tiered by CPA:

| Tier | Rule | Share of spend | Share of purchases | CPA |
|---|---|---|---|---|
| High | CPA below 54.41 | 36.6% | **69.3%** | 28.69 |
| Mid | 54.41 – 81.6 | 18.2% | 14.9% | 66.24 |
| Low | Above 81.6 or 0 purchases | **45.3%** | 15.8% | 156.34 |

**Nearly half the budget goes to segments that deliver one in six purchases.**

## 5. The opportunity
Moving **50% of the Low-tier budget** into High-tier segments, with total spend unchanged:

| | Today | After |
|---|---|---|
| Purchases | 1,079 | **~1,457 (+35%)** |
| CPA | 54.41 | **~40.29 (−26%)** |

The Power BI slider shows the result for any share from 0% to 100%.

## 6. Recommendations
1. **Shift budget from Low-tier to High-tier segments**, starting with 50%.
2. **Reduce spend on women 45–49 and on ages 40+**; scale men and women aged 30–34.
3. **Fix Campaign C's conversion** (audience targeting and landing page) instead of cutting bids.
4. **Scale the new interest codes (100–114) step by step** while monitoring CPA.
5. **Pause or rework interest 27**: 9% of total budget at 1.8× the average CPA.
6. **Improve enquiry follow-up and checkout**, especially for female audiences.
7. **Report conversion rate with and without view-through purchases** (2.83% vs 2.63%).

## 7. Caveats
- The projection assumes High-tier segments keep their CPA on extra budget. CPA usually rises with scale, so **−26% is an upper estimate**.
- Campaign A is very small (150 spend), so its CPA is not reliable on its own.
- No dates means no seasonality or trend; no revenue means CPA rather than ROI.

## 8. Next steps with more data
- Add **dates** to track CPA over time and test the reallocation as an A/B experiment
- Add **revenue per purchase** to optimise ROAS instead of CPA
- Map interest codes to **real interest names** for clearer targeting decisions
