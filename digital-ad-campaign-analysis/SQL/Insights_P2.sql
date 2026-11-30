/* =====================================================================
   DIGITAL AD CAMPAIGN - PERFORMANCE & BUDGET OPTIMISATION (MySQL)
   Data : Ad_campaign_clean.csv (1,143 Facebook ads, 3 campaigns)
   ===================================================================== */

-- SETUP: create the database, import Ad_campaign_clean.csv with the
-- Table Data Import Wizard, then rename the table and fix the first column
-- (Excel's "CSV UTF-8" adds a hidden BOM character to the first header).
CREATE DATABASE IF NOT EXISTS data_analytics_p2;
USE data_analytics_p2;

RENAME TABLE ad_campaign_clean TO ad_campaign;
ALTER TABLE ad_campaign RENAME COLUMN `ï»¿Ad_Id` TO Ad_Id;

-- CHECK: row count and totals after import (expect 1,143 rows)
SELECT * FROM ad_campaign LIMIT 10;

SELECT Campaign_Name, Interest_Group, COUNT(*) AS ads
FROM ad_campaign
GROUP BY Campaign_Name, Interest_Group
ORDER BY Campaign_Name, Interest_Group;

SELECT
    COUNT(*)                  AS total_rows,
    SUM(Impressions)          AS total_impressions,
    SUM(Clicks)               AS total_clicks,
    SUM(Spent)                AS total_spent,
    SUM(Total_Conversion)     AS total_conversions,
    SUM(Approved_Conversion)  AS approved_conversions,
    SUM(Is_View_Through)      AS view_through_rows
FROM ad_campaign;


/*   PART A  Basic business insights
     PART B  Where the business is lacking - and why
     PART C  Growth opportunities and predictions
     FINAL   Recommendations */


/* =====================================================================
   PART A - BASIC BUSINESS INSIGHTS
   ===================================================================== */

/* ---------------------------------------------------------------------
   A1. How did the ad account perform overall? (spend, reach, clicks, purchases and cost metrics)
   --------------------------------------------------------------------- */
SELECT
    COUNT(*) AS ads,
    SUM(Impressions) AS impressions,
    SUM(Clicks) AS clicks,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(100.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Clicks), 0), 2) AS cpc,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa,
    ROUND(1000.0 * SUM(Spent) / SUM(Impressions), 2) AS cpm,
    ROUND(100.0 * SUM(Approved_Conversion) / SUM(Total_Conversion), 2) AS approval_rate_pct
FROM ad_campaign;

/* ---------------------------------------------------------------------
   A2. Which campaign is the most cost-efficient, and how is the budget split between campaigns?
   --------------------------------------------------------------------- */
SELECT
    Campaign_Name,
    COUNT(*) AS ads,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa,
    ROUND(100.0 * SUM(Spent) / (SELECT SUM(Spent) FROM ad_campaign), 2) AS spend_share_pct,
    ROUND(100.0 * SUM(Approved_Conversion) / (SELECT SUM(Approved_Conversion) FROM ad_campaign), 2) AS conv_share_pct
FROM ad_campaign
GROUP BY Campaign_Name
ORDER BY cpa;


/* ---------------------------------------------------------------------
   A3. How does performance change by age group?
   --------------------------------------------------------------------- */
SELECT
    Age,
    COUNT(*) AS ads,
    SUM(Impressions) AS impressions,
    SUM(Clicks) AS clicks,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(100.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Clicks), 0), 2) AS cpc,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
GROUP BY Age
ORDER BY Age;

/* ---------------------------------------------------------------------
   A4. Do men or women convert better?
   --------------------------------------------------------------------- */
SELECT
    Gender,
    COUNT(*) AS ads,
    SUM(Impressions) AS impressions,
    SUM(Clicks) AS clicks,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(100.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Clicks), 0), 2) AS cpc,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
GROUP BY Gender;


/* ---------------------------------------------------------------------
   A5. Which age + gender combination is the best and the worst?
   --------------------------------------------------------------------- */
SELECT
    Age,
    Gender,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
GROUP BY Age, Gender
ORDER BY cpa;


/* ---------------------------------------------------------------------
   A6. Where do people drop out of the funnel? (Impression → Click → Enquiry → Purchase)
   --------------------------------------------------------------------- */
SELECT
    SUM(Impressions) AS impressions,
    SUM(Clicks) AS clicks,
    SUM(Total_Conversion) AS enquiries,
    SUM(Approved_Conversion) AS purchases,
    ROUND(100.0 * SUM(Clicks) / SUM(Impressions), 4) AS impression_to_click_pct,
    ROUND(100.0 * SUM(Total_Conversion) / SUM(Clicks), 2) AS click_to_enquiry_pct,
    ROUND(100.0 * SUM(Approved_Conversion) / SUM(Total_Conversion), 2) AS enquiry_to_purchase_pct
FROM ad_campaign;


/* =====================================================================
   PART B - WHERE THE BUSINESS IS LACKING, AND WHY
   ===================================================================== */

/* ---------------------------------------------------------------------
   B1. Why is Campaign C so much more expensive than Campaign B - is it the cost of clicks or the conversion of clicks?
   --------------------------------------------------------------------- */
SELECT
    Campaign_Name,
    ROUND(SUM(Spent) / NULLIF(SUM(Clicks), 0), 2) AS cpc,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
WHERE Campaign_Name IN ('Campaign B', 'Campaign C')
GROUP BY Campaign_Name;


/* ---------------------------------------------------------------------
   B2. How much money was spent on ads that produced ZERO purchases?
   --------------------------------------------------------------------- */
SELECT
    COUNT(*) AS ads_with_zero_purchases,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM ad_campaign), 2) AS pct_of_ads,
    ROUND(SUM(Spent), 2) AS wasted_spend,
    ROUND(100.0 * SUM(Spent) / (SELECT SUM(Spent) FROM ad_campaign), 2) AS pct_of_total_spend
FROM ad_campaign
WHERE Approved_Conversion = 0;


/* ---------------------------------------------------------------------
   B3. Which campaign wastes the most money on zero-purchase ads?
   --------------------------------------------------------------------- */
SELECT
    Campaign_Name,
    COUNT(*) AS zero_purchase_ads,
    ROUND(SUM(Spent), 2) AS wasted_spend
FROM ad_campaign
WHERE Approved_Conversion = 0
GROUP BY Campaign_Name
ORDER BY wasted_spend DESC;


/* ---------------------------------------------------------------------
   B4. Which interest audiences are the most expensive? (only interests with spend >= 500, so small numbers don't mislead)
   --------------------------------------------------------------------- */
SELECT
    Interest_Id,
    COUNT(*) AS ads,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
GROUP BY Interest_Id
HAVING SUM(Spent) >= 500
ORDER BY cpa DESC
LIMIT 5;


/* ---------------------------------------------------------------------
   B5. Which segments lose the most enquiries before purchase?
   --------------------------------------------------------------------- */
SELECT
    Age,
    Gender,
    SUM(Total_Conversion) AS enquiries,
    SUM(Approved_Conversion) AS purchases,
    ROUND(100.0 * SUM(Approved_Conversion) / SUM(Total_Conversion), 2) AS approval_rate_pct
FROM ad_campaign
GROUP BY Age, Gender
ORDER BY approval_rate_pct;

/* ---------------------------------------------------------------------
   B6. How much do view-through purchases (purchase with 0 clicks) inflate the conversion rate?
   --------------------------------------------------------------------- */
SELECT
    'All ads' AS ad_set,
    SUM(Clicks) AS clicks,
    SUM(Approved_Conversion) AS purchases,
    ROUND(100.0 * SUM(Approved_Conversion) / SUM(Clicks), 2) AS cvr_pct
FROM ad_campaign
UNION ALL
SELECT
    'Excluding view-through',
    SUM(Clicks),
    SUM(Approved_Conversion),
    ROUND(100.0 * SUM(Approved_Conversion) / SUM(Clicks), 2)
FROM ad_campaign
WHERE Is_View_Through = 0;


/* ---------------------------------------------------------------------
   B7. Which campaigns depend most on view-through purchases?
   --------------------------------------------------------------------- */
SELECT
    Campaign_Name,
    SUM(Is_View_Through) AS view_through_ads,
    SUM(CASE WHEN Is_View_Through = 1 THEN Approved_Conversion ELSE 0 END) AS view_through_purchases,
    SUM(Approved_Conversion) AS total_purchases,
    ROUND(100.0 * SUM(CASE WHEN Is_View_Through = 1 THEN Approved_Conversion ELSE 0 END)
          / SUM(Approved_Conversion), 2) AS pct_purchases_without_click
FROM ad_campaign
GROUP BY Campaign_Name;



/* =====================================================================
   PART C - GROWTH OPPORTUNITIES AND PREDICTIONS
   ===================================================================== */

/* ---------------------------------------------------------------------
   C1. Inside Campaign C, did the NEW interest codes (100-114) work better than the core ones (2-36)?
   --------------------------------------------------------------------- */
SELECT
    Interest_Group,
    COUNT(*) AS ads,
    ROUND(SUM(Spent), 2) AS spent,
    ROUND(100.0 * SUM(Spent) / (SELECT SUM(Spent) FROM ad_campaign WHERE Campaign_Name = 'Campaign C'), 2) AS spend_share_pct,
    ROUND(100.0 * SUM(Approved_Conversion) / NULLIF(SUM(Clicks), 0), 2) AS cvr_pct,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
WHERE Campaign_Name = 'Campaign C'
GROUP BY Interest_Group
ORDER BY cpa;


/* ---------------------------------------------------------------------
   C2. Which interests are the cheapest to convert? (spend >= 500) - candidates to scale
   --------------------------------------------------------------------- */
SELECT
    Interest_Id,
    COUNT(*) AS ads,
    ROUND(SUM(Spent), 2) AS spent,
    SUM(Approved_Conversion) AS conversions,
    ROUND(SUM(Spent) / NULLIF(SUM(Approved_Conversion), 0), 2) AS cpa
FROM ad_campaign
GROUP BY Interest_Id
HAVING SUM(Spent) >= 500
ORDER BY cpa
LIMIT 5;


/* ---------------------------------------------------------------------
   C3. If we group every Age + Gender + Interest combination into High / Mid / Low performers, where does the money go?
   Rule: Low = 0 purchases OR CPA > 1.5 x overall CPA (81.6) · High = CPA below overall CPA (54.41) · Mid = in between.
   Step 1 builds a small summary table, Step 2 reads it.
   --------------------------------------------------------------------- */
-- Step 1: build the segment summary table
DROP TABLE IF EXISTS segment_summary;
CREATE TABLE segment_summary AS
SELECT
    Age,
    Gender,
    Interest_Id,
    COUNT(*) AS ads,
    SUM(Spent) AS spent,
    SUM(Approved_Conversion) AS conversions,
    CASE
        WHEN SUM(Approved_Conversion) = 0                                THEN 'Low'
        WHEN SUM(Spent) / SUM(Approved_Conversion) > 1.5 * 54.41         THEN 'Low'
        WHEN SUM(Spent) / SUM(Approved_Conversion) < 54.41               THEN 'High'
        ELSE 'Mid'
    END AS tier
FROM ad_campaign
GROUP BY Age, Gender, Interest_Id;

-- Step 2: compare the tiers
SELECT
    tier,
    COUNT(*) AS segments,
    ROUND(SUM(spent), 2) AS spent,
    SUM(conversions) AS conversions,
    ROUND(SUM(spent) / NULLIF(SUM(conversions), 0), 2) AS cpa,
    ROUND(100.0 * SUM(spent) / (SELECT SUM(spent) FROM segment_summary), 2) AS spend_share_pct,
    ROUND(100.0 * SUM(conversions) / (SELECT SUM(conversions) FROM segment_summary), 2) AS conv_share_pct
FROM segment_summary
GROUP BY tier
ORDER BY cpa;


/* ---------------------------------------------------------------------
   C4. PREDICTION: What happens if we move 50% of the Low-tier budget into High-tier segments?
   --------------------------------------------------------------------- */
SELECT
    ROUND(SUM(spent) / SUM(conversions), 2) AS current_cpa,
    SUM(conversions) AS current_conversions,
    ROUND(SUM(conversions)
          - 0.5 * SUM(CASE WHEN tier = 'Low'  THEN conversions ELSE 0 END)
          + 0.5 * SUM(CASE WHEN tier = 'Low'  THEN spent ELSE 0 END)
                / (SUM(CASE WHEN tier = 'High' THEN spent ELSE 0 END)
                   / SUM(CASE WHEN tier = 'High' THEN conversions ELSE 0 END)), 0) AS new_conversions,
    ROUND(SUM(spent) / (SUM(conversions)
          - 0.5 * SUM(CASE WHEN tier = 'Low'  THEN conversions ELSE 0 END)
          + 0.5 * SUM(CASE WHEN tier = 'Low'  THEN spent ELSE 0 END)
                / (SUM(CASE WHEN tier = 'High' THEN spent ELSE 0 END)
                   / SUM(CASE WHEN tier = 'High' THEN conversions ELSE 0 END))), 2) AS new_cpa
FROM segment_summary;


/* ---------------------------------------------------------------------
   C5. Which exact segments should get the extra budget? (at least 10 purchases, lowest CPA first)
   --------------------------------------------------------------------- */
SELECT
    Age,
    Gender,
    Interest_Id,
    ads,
    ROUND(spent, 2) AS spent,
    conversions,
    ROUND(spent / conversions, 2) AS cpa
FROM segment_summary
WHERE conversions >= 10
ORDER BY cpa
LIMIT 10;
