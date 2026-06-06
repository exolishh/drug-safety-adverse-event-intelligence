-- ============================================
-- Drug Safety & Adverse Event Intelligence
-- SQL Analysis — 7 Business Queries
-- ============================================


-- Q1: Top 15 drugs by adverse event volume
SELECT 
    drugName,
    COUNT(*) as total_reviews,
    SUM(adverse_event) as adverse_events,
    ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
    ROUND(AVG(rating), 2) as avg_rating
FROM drug_reviews
GROUP BY drugName
HAVING total_reviews >= 100
ORDER BY adverse_events DESC
LIMIT 15;


-- Q2: Adverse event rate by condition category
SELECT 
    condition_category,
    COUNT(*) as total_reviews,
    SUM(adverse_event) as adverse_events,
    ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
    ROUND(AVG(rating), 2) as avg_rating,
    ROUND(AVG(effective) * 100.0, 1) as effectiveness_rate_pct
FROM drug_reviews
GROUP BY condition_category
ORDER BY ae_rate_pct DESC;


-- Q3: CTE — Drug safety scorecard
WITH drug_metrics AS (
    SELECT 
        drugName,
        condition_category,
        COUNT(*) as total_reviews,
        ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
        ROUND(AVG(rating), 2) as avg_rating,
        ROUND(AVG(effective) * 100.0, 1) as effectiveness_pct,
        ROUND(AVG(usefulCount), 1) as avg_useful_votes
    FROM drug_reviews
    GROUP BY drugName, condition_category
    HAVING total_reviews >= 100
),
drug_scored AS (
    SELECT *,
        CASE
            WHEN ae_rate_pct >= 50 THEN 'Critical Risk'
            WHEN ae_rate_pct >= 35 THEN 'High Risk'
            WHEN ae_rate_pct >= 20 THEN 'Medium Risk'
            ELSE 'Low Risk'
        END as risk_level
    FROM drug_metrics
)
SELECT 
    risk_level,
    COUNT(*) as drug_count,
    ROUND(AVG(total_reviews), 0) as avg_reviews,
    ROUND(AVG(ae_rate_pct), 1) as avg_ae_rate,
    ROUND(AVG(effectiveness_pct), 1) as avg_effectiveness
FROM drug_scored
GROUP BY risk_level
ORDER BY avg_ae_rate DESC;


-- Q4: High volume + high adverse rate drugs
SELECT 
    drugName,
    condition_category,
    COUNT(*) as total_reviews,
    ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
    ROUND(AVG(rating), 2) as avg_rating,
    ROUND(AVG(effective) * 100, 1) as effectiveness_pct
FROM drug_reviews
GROUP BY drugName, condition_category
HAVING total_reviews >= 200
AND ae_rate_pct >= 40
ORDER BY total_reviews DESC
LIMIT 15;


-- Q5: Window function — drug risk rank within condition
WITH drug_metrics AS (
    SELECT 
        drugName,
        condition_category,
        COUNT(*) as total_reviews,
        ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
        ROUND(AVG(rating), 2) as avg_rating
    FROM drug_reviews
    GROUP BY drugName, condition_category
    HAVING total_reviews >= 100
)
SELECT *,
    RANK() OVER (
        PARTITION BY condition_category
        ORDER BY ae_rate_pct DESC
    ) as risk_rank_in_category
FROM drug_metrics
ORDER BY condition_category, risk_rank_in_category
LIMIT 25;


-- Q6: Year over year adverse event trend
SELECT 
    year,
    COUNT(*) as total_reviews,
    SUM(adverse_event) as adverse_events,
    ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
    ROUND(AVG(rating), 2) as avg_rating
FROM drug_reviews
WHERE year BETWEEN 2009 AND 2017
GROUP BY year
ORDER BY year;


-- Q7: Risk-benefit drug ranking
SELECT 
    drugName,
    condition_category,
    COUNT(*) as total_reviews,
    ROUND(AVG(effective) * 100, 1) as effectiveness_pct,
    ROUND(SUM(adverse_event) * 100.0 / COUNT(*), 1) as ae_rate_pct,
    ROUND(AVG(effective) * 100 - 
          SUM(adverse_event) * 100.0 / COUNT(*), 1) as risk_benefit_score
FROM drug_reviews
GROUP BY drugName, condition_category
HAVING total_reviews >= 200
ORDER BY risk_benefit_score DESC
LIMIT 15;
