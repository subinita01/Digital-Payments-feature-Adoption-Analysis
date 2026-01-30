-- =====================================================
-- Digital Payments Feature - Funnel Analysis
-- =====================================================
-- Analyzes user progression through key stages:
-- Signup → First Transaction → Repeat Transaction
-- Identifies drop-off points in the user journey
-- =====================================================
--
-- DATABASE COMPATIBILITY NOTES:
-- - DATEDIFF: SQL Server syntax (DATEDIFF(day, date1, date2))
--   For PostgreSQL: Use (date2 - date1)
--   For MySQL: Use DATEDIFF(date2, date1)
-- =====================================================

WITH user_journey AS (
    -- Map each user's journey through the funnel
    SELECT 
        u.user_id,
        u.signup_date,
        -- First transaction attempt (any status)
        MIN(t.txn_date) AS first_txn_attempt_date,
        -- First successful transaction
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date,
        -- Second successful transaction
        MIN(CASE 
            WHEN t.status = 'Success' 
            AND t.txn_date > (
                SELECT MIN(t2.txn_date) 
                FROM transactions t2 
                WHERE t2.user_id = u.user_id AND t2.status = 'Success'
            )
            THEN t.txn_date 
        END) AS second_successful_txn_date,
        -- Count of successful transactions
        COUNT(DISTINCT CASE WHEN t.status = 'Success' THEN t.transaction_id END) AS successful_txn_count
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
),
funnel_stages AS (
    -- Categorize users into funnel stages
    SELECT 
        user_id,
        signup_date,
        CASE 
            WHEN first_successful_txn_date IS NULL THEN 'Signed Up - Never Transacted'
            WHEN second_successful_txn_date IS NULL THEN 'First Transaction Only'
            ELSE 'Repeat User'
        END AS funnel_stage,
        first_successful_txn_date,
        second_successful_txn_date,
        successful_txn_count,
        -- Time to first transaction (in days)
        -- Note: DATEDIFF syntax varies by database
        -- SQL Server: DATEDIFF(day, signup_date, first_successful_txn_date)
        -- PostgreSQL: (first_successful_txn_date - signup_date)
        -- MySQL: DATEDIFF(first_successful_txn_date, signup_date)
        CASE 
            WHEN first_successful_txn_date IS NOT NULL 
            THEN DATEDIFF(day, signup_date, first_successful_txn_date)
        END AS days_to_first_txn,
        -- Time between first and second transaction (in days)
        CASE 
            WHEN second_successful_txn_date IS NOT NULL 
            THEN DATEDIFF(day, first_successful_txn_date, second_successful_txn_date)
        END AS days_to_second_txn
    FROM user_journey
)
SELECT 
    -- Funnel Stage Distribution
    funnel_stage,
    COUNT(*) AS user_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS percentage_of_total,
    
    -- Conversion Metrics
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS conversion_rate_pct,
    
    -- Time Metrics (Average days)
    ROUND(AVG(days_to_first_txn), 2) AS avg_days_to_first_txn,
    ROUND(AVG(days_to_second_txn), 2) AS avg_days_to_second_txn,
    
    -- Transaction Count Metrics
    ROUND(AVG(successful_txn_count), 2) AS avg_successful_txns
    
FROM funnel_stages
GROUP BY funnel_stage
ORDER BY 
    CASE funnel_stage
        WHEN 'Signed Up - Never Transacted' THEN 1
        WHEN 'First Transaction Only' THEN 2
        WHEN 'Repeat User' THEN 3
    END;

-- =====================================================
-- Funnel Drop-off Analysis
-- =====================================================

SELECT 
    'Stage 1: Signup' AS stage,
    COUNT(DISTINCT user_id) AS users,
    100.0 AS conversion_rate_pct
FROM users

UNION ALL

SELECT 
    'Stage 2: First Transaction' AS stage,
    COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NOT NULL THEN user_id END) AS users,
    ROUND(COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NOT NULL THEN user_id END) * 100.0 / 
          COUNT(DISTINCT user_id), 2) AS conversion_rate_pct
FROM user_journey

UNION ALL

SELECT 
    'Stage 3: Repeat Transaction' AS stage,
    COUNT(DISTINCT CASE WHEN second_successful_txn_date IS NOT NULL THEN user_id END) AS users,
    ROUND(COUNT(DISTINCT CASE WHEN second_successful_txn_date IS NOT NULL THEN user_id END) * 100.0 / 
          COUNT(DISTINCT user_id), 2) AS conversion_rate_pct
FROM user_journey
ORDER BY 
    CASE stage
        WHEN 'Stage 1: Signup' THEN 1
        WHEN 'Stage 2: First Transaction' THEN 2
        WHEN 'Stage 3: Repeat Transaction' THEN 3
    END;

-- =====================================================
-- Drop-off Rate by Stage
-- =====================================================

WITH user_journey AS (
    SELECT 
        u.user_id,
        u.signup_date,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date,
        MIN(CASE 
            WHEN t.status = 'Success' 
            AND t.txn_date > (
                SELECT MIN(t2.txn_date) 
                FROM transactions t2 
                WHERE t2.user_id = u.user_id AND t2.status = 'Success'
            )
            THEN t.txn_date 
        END) AS second_successful_txn_date
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
)
SELECT 
    'Signup to First Transaction' AS drop_off_stage,
    COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NULL THEN user_id END) AS dropped_users,
    COUNT(DISTINCT user_id) AS total_users_at_stage,
    ROUND(COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NULL THEN user_id END) * 100.0 / 
          COUNT(DISTINCT user_id), 2) AS drop_off_rate_pct
FROM user_journey

UNION ALL

SELECT 
    'First Transaction to Repeat' AS drop_off_stage,
    COUNT(DISTINCT CASE 
        WHEN first_successful_txn_date IS NOT NULL 
        AND second_successful_txn_date IS NULL 
        THEN user_id 
    END) AS dropped_users,
    COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NOT NULL THEN user_id END) AS total_users_at_stage,
    ROUND(COUNT(DISTINCT CASE 
        WHEN first_successful_txn_date IS NOT NULL 
        AND second_successful_txn_date IS NULL 
        THEN user_id 
    END) * 100.0 / 
    NULLIF(COUNT(DISTINCT CASE WHEN first_successful_txn_date IS NOT NULL THEN user_id END), 0), 2) AS drop_off_rate_pct
FROM user_journey;

-- =====================================================
-- Funnel Insights:
-- =====================================================
-- 1. Identifies where users drop off in the journey
-- 2. Measures time to first transaction (activation speed)
-- 3. Measures time between first and second transaction (retention speed)
-- 4. Shows conversion rates at each stage
-- =====================================================

