-- =====================================================
-- Digital Payments Feature - KPI Analysis
-- =====================================================
-- This query calculates core product metrics for
-- evaluating digital payments feature adoption
-- =====================================================

WITH user_metrics AS (
    -- Calculate user-level metrics
    SELECT 
        u.user_id,
        u.signup_date,
        COUNT(DISTINCT CASE WHEN t.status = 'Success' THEN t.transaction_id END) AS successful_txns,
        COUNT(DISTINCT t.transaction_id) AS total_txns,
        MIN(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS first_successful_txn_date,
        MAX(CASE WHEN t.status = 'Success' THEN t.txn_date END) AS last_successful_txn_date,
        SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END) AS total_amount
    FROM users u
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
),
aggregate_metrics AS (
    -- Aggregate metrics across all users
    SELECT 
        COUNT(DISTINCT u.user_id) AS total_users,
        COUNT(DISTINCT CASE WHEN um.successful_txns >= 1 THEN u.user_id END) AS activated_users,
        COUNT(DISTINCT CASE WHEN um.successful_txns >= 2 THEN u.user_id END) AS repeat_users,
        COUNT(DISTINCT CASE WHEN um.successful_txns = 0 THEN u.user_id END) AS drop_off_users,
        SUM(um.successful_txns) AS total_successful_transactions,
        AVG(um.successful_txns) AS avg_transactions_per_user,
        AVG(CASE WHEN um.successful_txns > 0 THEN um.successful_txns END) AS avg_txns_per_activated_user,
        SUM(um.total_amount) AS total_gmv,
        AVG(CASE WHEN um.successful_txns > 0 THEN um.total_amount END) AS avg_gmv_per_activated_user
    FROM users u
    LEFT JOIN user_metrics um ON u.user_id = um.user_id
)
SELECT 
    -- Core User Metrics
    total_users,
    activated_users,
    repeat_users,
    drop_off_users,
    
    -- Activation Metrics
    ROUND(activated_users * 100.0 / NULLIF(total_users, 0), 2) AS activation_rate_pct,
    
    -- Repeat Usage Metrics
    ROUND(repeat_users * 100.0 / NULLIF(activated_users, 0), 2) AS repeat_usage_rate_pct,
    ROUND(repeat_users * 100.0 / NULLIF(total_users, 0), 2) AS repeat_rate_of_total_users_pct,
    
    -- Drop-off Metrics
    ROUND(drop_off_users * 100.0 / NULLIF(total_users, 0), 2) AS drop_off_rate_pct,
    
    -- Transaction Frequency Metrics
    ROUND(avg_transactions_per_user, 2) AS avg_transaction_frequency,
    ROUND(avg_txns_per_activated_user, 2) AS avg_txns_per_activated_user,
    
    -- Transaction Volume Metrics
    total_successful_transactions,
    ROUND(total_gmv, 2) AS total_gmv,
    ROUND(avg_gmv_per_activated_user, 2) AS avg_gmv_per_activated_user
    
FROM aggregate_metrics;

-- =====================================================
-- KPI Definitions:
-- =====================================================
-- 1. Total Users: All users who signed up
-- 2. Activated Users: Users with ≥1 successful transaction
-- 3. Activation Rate: % of users who made at least 1 transaction
-- 4. Repeat Users: Users with ≥2 successful transactions
-- 5. Repeat Usage Rate: % of activated users who transacted 2+ times
-- 6. Drop-off Rate: % of users who signed up but never transacted
-- 7. Avg Transaction Frequency: Average transactions per user (all users)
-- 8. Avg Txns per Activated User: Average transactions for activated users only
-- 9. Total GMV: Gross Merchandise Value (sum of all successful transaction amounts)
-- 10. Avg GMV per Activated User: Average transaction value for activated users
-- =====================================================

