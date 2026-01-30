-- =====================================================
-- Digital Payments Feature - Retention Analysis
-- =====================================================
-- Cohort-based retention analysis for 7-day and 30-day periods
-- Measures user return behavior after first transaction
-- =====================================================
-- 
-- DATABASE COMPATIBILITY NOTES:
-- - DATEDIFF: SQL Server syntax (DATEDIFF(day, date1, date2))
--   For PostgreSQL: Use (date2 - date1)
--   For MySQL: Use DATEDIFF(date2, date1)
-- - DATE_TRUNC: Replaced with YEAR/MONTH extraction for compatibility
-- - PERCENTILE_CONT: Replaced with subquery-based median calculation
-- =====================================================

WITH user_first_txn AS (
    -- Get first successful transaction date for each user
    SELECT 
        u.user_id,
        u.signup_date,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
    HAVING MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) IS NOT NULL
),
user_subsequent_txns AS (
    -- Get all transactions after first successful transaction
    SELECT 
        uft.user_id,
        uft.first_successful_txn_date,
        t.txn_date,
        t.status,
        DATEDIFF(day, uft.first_successful_txn_date, t.txn_date) AS days_since_first_txn
    FROM user_first_txn uft
    INNER JOIN transactions t ON uft.user_id = t.user_id
    WHERE t.status = 'Success'
    AND t.txn_date > uft.first_successful_txn_date
),
retention_flags AS (
    -- Flag users who returned within 7 and 30 days
    SELECT 
        uft.user_id,
        uft.first_successful_txn_date,
        CASE WHEN EXISTS (
            SELECT 1 FROM user_subsequent_txns ust 
            WHERE ust.user_id = uft.user_id 
            AND ust.days_since_first_txn BETWEEN 1 AND 7
        ) THEN 1 ELSE 0 END AS retained_7day,
        CASE WHEN EXISTS (
            SELECT 1 FROM user_subsequent_txns ust 
            WHERE ust.user_id = uft.user_id 
            AND ust.days_since_first_txn BETWEEN 1 AND 30
        ) THEN 1 ELSE 0 END AS retained_30day
    FROM user_first_txn uft
)
SELECT 
    COUNT(*) AS total_activated_users,
    SUM(retained_7day) AS users_retained_7day,
    SUM(retained_30day) AS users_retained_30day,
    ROUND(SUM(retained_7day) * 100.0 / COUNT(*), 2) AS retention_rate_7day_pct,
    ROUND(SUM(retained_30day) * 100.0 / COUNT(*), 2) AS retention_rate_30day_pct
FROM retention_flags;

-- =====================================================
-- Cohort-Based Retention Analysis
-- =====================================================
-- Retention by signup month cohort

WITH user_first_txn AS (
    SELECT 
        u.user_id,
        u.signup_date,
        -- Extract year-month for cohort grouping (compatible across databases)
        CAST(YEAR(u.signup_date) AS VARCHAR) + '-' + 
        RIGHT('0' + CAST(MONTH(u.signup_date) AS VARCHAR), 2) AS signup_month,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
    HAVING MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) IS NOT NULL
),
user_subsequent_txns AS (
    SELECT 
        uft.user_id,
        uft.signup_month,
        uft.first_successful_txn_date,
        t.txn_date,
        DATEDIFF(day, uft.first_successful_txn_date, t.txn_date) AS days_since_first_txn
    FROM user_first_txn uft
    INNER JOIN transactions t ON uft.user_id = t.user_id
    WHERE t.status = 'Success'
    AND t.txn_date > uft.first_successful_txn_date
),
cohort_retention AS (
    SELECT 
        signup_month,
        COUNT(DISTINCT user_id) AS cohort_size,
        COUNT(DISTINCT CASE 
            WHEN EXISTS (
                SELECT 1 FROM user_subsequent_txns ust 
                WHERE ust.user_id = uft.user_id 
                AND ust.days_since_first_txn BETWEEN 1 AND 7
            ) THEN user_id 
        END) AS retained_7day,
        COUNT(DISTINCT CASE 
            WHEN EXISTS (
                SELECT 1 FROM user_subsequent_txns ust 
                WHERE ust.user_id = uft.user_id 
                AND ust.days_since_first_txn BETWEEN 1 AND 30
            ) THEN user_id 
        END) AS retained_30day
    FROM user_first_txn uft
    GROUP BY signup_month
)
SELECT 
    signup_month,
    cohort_size,
    retained_7day,
    retained_30day,
    ROUND(retained_7day * 100.0 / NULLIF(cohort_size, 0), 2) AS retention_rate_7day_pct,
    ROUND(retained_30day * 100.0 / NULLIF(cohort_size, 0), 2) AS retention_rate_30day_pct
FROM cohort_retention
ORDER BY signup_month;

-- =====================================================
-- Session-Based Retention Analysis
-- =====================================================
-- Measures return behavior using session data

WITH user_first_txn AS (
    SELECT 
        u.user_id,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id
    HAVING MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) IS NOT NULL
),
user_sessions_after_txn AS (
    SELECT 
        uft.user_id,
        uft.first_successful_txn_date,
        s.session_date,
        -- DATEDIFF syntax (adjust for your database)
        DATEDIFF(day, uft.first_successful_txn_date, s.session_date) AS days_since_first_txn
        -- For PostgreSQL: (s.session_date - uft.first_successful_txn_date) AS days_since_first_txn
        -- For MySQL: DATEDIFF(s.session_date, uft.first_successful_txn_date) AS days_since_first_txn
    FROM user_first_txn uft
    INNER JOIN sessions s ON uft.user_id = s.user_id
    WHERE s.session_date > uft.first_successful_txn_date
),
session_retention AS (
    SELECT 
        uft.user_id,
        CASE WHEN EXISTS (
            SELECT 1 FROM user_sessions_after_txn usat 
            WHERE usat.user_id = uft.user_id 
            AND usat.days_since_first_txn BETWEEN 1 AND 7
        ) THEN 1 ELSE 0 END AS session_retained_7day,
        CASE WHEN EXISTS (
            SELECT 1 FROM user_sessions_after_txn usat 
            WHERE usat.user_id = uft.user_id 
            AND usat.days_since_first_txn BETWEEN 1 AND 30
        ) THEN 1 ELSE 0 END AS session_retained_30day
    FROM user_first_txn uft
)
SELECT 
    COUNT(*) AS total_activated_users,
    SUM(session_retained_7day) AS users_with_sessions_7day,
    SUM(session_retained_30day) AS users_with_sessions_30day,
    ROUND(SUM(session_retained_7day) * 100.0 / COUNT(*), 2) AS session_retention_rate_7day_pct,
    ROUND(SUM(session_retained_30day) * 100.0 / COUNT(*), 2) AS session_retention_rate_30day_pct
FROM session_retention;

-- =====================================================
-- Time-to-Return Analysis
-- =====================================================
-- Average days until second transaction

WITH user_first_txn AS (
    SELECT 
        u.user_id,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id
    HAVING MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) IS NOT NULL
),
user_second_txn AS (
    SELECT 
        uft.user_id,
        uft.first_successful_txn_date,
        MIN(t.txn_date) AS second_successful_txn_date,
        -- DATEDIFF syntax (adjust for your database)
        DATEDIFF(day, uft.first_successful_txn_date, MIN(t.txn_date)) AS days_to_second_txn
        -- For PostgreSQL: (MIN(t.txn_date) - uft.first_successful_txn_date) AS days_to_second_txn
        -- For MySQL: DATEDIFF(MIN(t.txn_date), uft.first_successful_txn_date) AS days_to_second_txn
    FROM user_first_txn uft
    INNER JOIN transactions t ON uft.user_id = t.user_id
    WHERE t.status = 'Success'
    AND t.txn_date > uft.first_successful_txn_date
    GROUP BY uft.user_id, uft.first_successful_txn_date
)
SELECT 
    COUNT(*) AS users_with_repeat_txns,
    ROUND(AVG(days_to_second_txn), 2) AS avg_days_to_second_txn,
    -- Median calculation (varies by database)
    -- SQL Server: PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY days_to_second_txn)
    -- Alternative: Use subquery to find 50th percentile
    (SELECT TOP 1 days_to_second_txn 
     FROM user_second_txn 
     ORDER BY days_to_second_txn 
     OFFSET (SELECT COUNT(*) FROM user_second_txn) / 2 ROWS FETCH NEXT 1 ROW ONLY
    ) AS median_days_to_second_txn,
    MIN(days_to_second_txn) AS min_days_to_second_txn,
    MAX(days_to_second_txn) AS max_days_to_second_txn
FROM user_second_txn;

-- =====================================================
-- Retention Insights:
-- =====================================================
-- 1. Overall 7-day and 30-day retention rates
-- 2. Cohort-based retention by signup month
-- 3. Session-based retention (app engagement)
-- 4. Time-to-return metrics (how quickly users come back)
-- =====================================================

