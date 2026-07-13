CREATE DATABASE churn_analysis;

USE churn_analysis;

SHOW TABLES;

SELECT *
FROM `wa_fn-usec_-telco-customer-churn`
LIMIT 10;


SELECT 
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS total_churned,
    SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) AS total_retained,
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
    ) AS churn_rate_percent
FROM `wa_fn-usec_-telco-customer-churn`;

SELECT 
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) AS retained,
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
    ) AS churn_rate_percent
FROM `wa_fn-usec_-telco-customer-churn`
GROUP BY Contract
ORDER BY churn_rate_percent DESC;

-- Group customers by how long they've been with the company
SELECT 
    CASE 
        WHEN tenure BETWEEN 0 AND 12 THEN '1. New (0-12 months)'
        WHEN tenure BETWEEN 13 AND 24 THEN '2. Developing (13-24 months)'
        WHEN tenure BETWEEN 25 AND 48 THEN '3. Established (25-48 months)'
        ELSE '4. Loyal (49+ months)'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
    ) AS churn_rate_percent
FROM `wa_fn-usec_-telco-customer-churn`
GROUP BY tenure_group
ORDER BY tenure_group;

-- Identify high risk customers still with the company
-- High risk = month-to-month contract + high charges + new customer
SELECT 
    customerID,
    Contract,
    tenure,
    MonthlyCharges,
    InternetService,
    TechSupport,
    'HIGH RISK' AS risk_flag
FROM `wa_fn-usec_-telco-customer-churn`
WHERE 
    Churn = 'No'                    -- still a customer
    AND Contract = 'Month-to-month' -- no long term commitment
    AND MonthlyCharges > 65         -- paying above average
    AND tenure < 12                 -- new customer
ORDER BY MonthlyCharges DESC;

-- Does the type of internet service affect churn?
SELECT 
    InternetService,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1
    ) AS churn_rate_percent,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges
FROM `wa_fn-usec_-telco-customer-churn`
GROUP BY InternetService
ORDER BY churn_rate_percent DESC;

-- How much monthly revenue is the company losing to churn?
SELECT 
    ROUND(SUM(MonthlyCharges), 2) AS monthly_revenue_lost,
    ROUND(SUM(MonthlyCharges) * 12, 2) AS annual_revenue_lost,
    COUNT(*) AS customers_lost,
    ROUND(AVG(MonthlyCharges), 2) AS avg_charge_per_churned_customer
FROM `wa_fn-usec_-telco-customer-churn`


WHERE Churn = 'Yes';