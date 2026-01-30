-- =====================================================
-- Digital Payments Feature - Segmentation Analysis
-- =====================================================
-- KPIs segmented by:
-- 1. City Tier (Tier 1, 2, 3)
-- 2. Device Type (Android, iOS)
-- 3. Acquisition Channel (Organic, Referral, Paid)
-- 4. Payment Method (UPI, Wallet, Card)
-- =====================================================

-- Helper CTE to determine city tier
WITH city_tiers AS (
    SELECT 
        city,
        CASE 
            WHEN city IN ('Mumbai', 'Delhi', 'Bangalore', 'Hyderabad', 'Chennai', 'Pune', 'Kolkata', 'Ahmedabad') 
            THEN 'Tier 1'
            WHEN city IN ('Jaipur', 'Surat', 'Lucknow', 'Kanpur', 'Nagpur', 'Indore', 'Thane', 'Bhopal', 'Visakhapatnam') 
            THEN 'Tier 2'
            ELSE 'Tier 3'
        END AS city_tier
    FROM (SELECT DISTINCT city FROM users) u
),
user_segments AS (
    SELECT 
        u.user_id,
        ct.city_tier,
        u.device_type,
        u.acquisition_channel,
        COUNT(DISTINCT CASE WHEN t.status = 'Success' THEN t.transaction_id END) AS successful_txns,
        COUNT(DISTINCT t.transaction_id) AS total_txns,
        SUM(CASE WHEN t.status = 'Success' THEN t.amount ELSE 0 END) AS total_gmv
    FROM users u
    LEFT JOIN city_tiers ct ON u.city = ct.city
    LEFT JOIN transactions t ON u.user_id = t.user_id
    GROUP BY u.user_id, ct.city_tier, u.device_type, u.acquisition_channel
)

-- =====================================================
-- Segmentation by City Tier
-- =====================================================

SELECT 
    'City Tier' AS segment_type,
    city_tier AS segment_value,
    COUNT(*) AS total_users,
    COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
    COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) AS repeat_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END), 0), 2) AS repeat_rate_pct,
    ROUND(AVG(successful_txns), 2) AS avg_txns_per_user,
    ROUND(SUM(total_gmv), 2) AS total_gmv,
    ROUND(AVG(CASE WHEN successful_txns > 0 THEN total_gmv END), 2) AS avg_gmv_per_activated_user
FROM user_segments
WHERE city_tier IS NOT NULL
GROUP BY city_tier
ORDER BY 
    CASE city_tier
        WHEN 'Tier 1' THEN 1
        WHEN 'Tier 2' THEN 2
        WHEN 'Tier 3' THEN 3
    END

UNION ALL

-- =====================================================
-- Segmentation by Device Type
-- =====================================================

SELECT 
    'Device Type' AS segment_type,
    device_type AS segment_value,
    COUNT(*) AS total_users,
    COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
    COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) AS repeat_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END), 0), 2) AS repeat_rate_pct,
    ROUND(AVG(successful_txns), 2) AS avg_txns_per_user,
    ROUND(SUM(total_gmv), 2) AS total_gmv,
    ROUND(AVG(CASE WHEN successful_txns > 0 THEN total_gmv END), 2) AS avg_gmv_per_activated_user
FROM user_segments
GROUP BY device_type
ORDER BY segment_type, segment_value

UNION ALL

-- =====================================================
-- Segmentation by Acquisition Channel
-- =====================================================

SELECT 
    'Acquisition Channel' AS segment_type,
    acquisition_channel AS segment_value,
    COUNT(*) AS total_users,
    COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
    COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) AS repeat_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END), 0), 2) AS repeat_rate_pct,
    ROUND(AVG(successful_txns), 2) AS avg_txns_per_user,
    ROUND(SUM(total_gmv), 2) AS total_gmv,
    ROUND(AVG(CASE WHEN successful_txns > 0 THEN total_gmv END), 2) AS avg_gmv_per_activated_user
FROM user_segments
GROUP BY acquisition_channel
ORDER BY segment_type, segment_value;

-- =====================================================
-- Payment Method Analysis
-- =====================================================

SELECT 
    payment_method,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    COUNT(DISTINCT CASE WHEN status = 'Success' THEN transaction_id END) AS successful_transactions,
    COUNT(DISTINCT CASE WHEN status = 'Failed' THEN transaction_id END) AS failed_transactions,
    ROUND(COUNT(DISTINCT CASE WHEN status = 'Success' THEN transaction_id END) * 100.0 / 
          COUNT(DISTINCT transaction_id), 2) AS success_rate_pct,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(SUM(CASE WHEN status = 'Success' THEN amount ELSE 0 END), 2) AS total_gmv,
    ROUND(AVG(CASE WHEN status = 'Success' THEN amount END), 2) AS avg_transaction_value,
    ROUND(SUM(CASE WHEN status = 'Success' THEN amount ELSE 0 END) / 
          NULLIF(COUNT(DISTINCT CASE WHEN status = 'Success' THEN user_id END), 0), 2) AS avg_gmv_per_user
FROM transactions
GROUP BY payment_method
ORDER BY total_transactions DESC;

-- =====================================================
-- Combined Segmentation: Device + Channel
-- =====================================================

SELECT 
    device_type,
    acquisition_channel,
    COUNT(*) AS total_users,
    COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
    COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) AS repeat_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) * 100.0 / 
          NULLIF(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END), 0), 2) AS repeat_rate_pct,
    ROUND(AVG(successful_txns), 2) AS avg_txns_per_user
FROM user_segments
GROUP BY device_type, acquisition_channel
ORDER BY device_type, acquisition_channel;

-- =====================================================
-- City Tier + Device Type Analysis
-- =====================================================

SELECT 
    city_tier,
    device_type,
    COUNT(*) AS total_users,
    COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
    ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
    ROUND(AVG(successful_txns), 2) AS avg_txns_per_user,
    ROUND(SUM(total_gmv), 2) AS total_gmv
FROM user_segments
WHERE city_tier IS NOT NULL
GROUP BY city_tier, device_type
ORDER BY city_tier, device_type;

-- =====================================================
-- Top Performing Segments
-- =====================================================

WITH segment_performance AS (
    SELECT 
        city_tier,
        device_type,
        acquisition_channel,
        COUNT(*) AS total_users,
        COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) AS activated_users,
        ROUND(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END) * 100.0 / COUNT(*), 2) AS activation_rate_pct,
        COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) AS repeat_users,
        ROUND(COUNT(CASE WHEN successful_txns >= 2 THEN 1 END) * 100.0 / 
              NULLIF(COUNT(CASE WHEN successful_txns >= 1 THEN 1 END), 0), 2) AS repeat_rate_pct,
        ROUND(AVG(successful_txns), 2) AS avg_txns_per_user
    FROM user_segments
    WHERE city_tier IS NOT NULL
    GROUP BY city_tier, device_type, acquisition_channel
)
SELECT 
    city_tier,
    device_type,
    acquisition_channel,
    total_users,
    activated_users,
    activation_rate_pct,
    repeat_users,
    repeat_rate_pct,
    avg_txns_per_user
FROM segment_performance
WHERE total_users >= 10  -- Filter for meaningful sample sizes
ORDER BY activation_rate_pct DESC, repeat_rate_pct DESC
LIMIT 10;

-- =====================================================
-- Segmentation Insights:
-- =====================================================
-- 1. Identifies which segments have highest activation
-- 2. Shows which segments have best retention
-- 3. Reveals payment method preferences and success rates
-- 4. Highlights opportunities for targeted interventions
-- =====================================================

