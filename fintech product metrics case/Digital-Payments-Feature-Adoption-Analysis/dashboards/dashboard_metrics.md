# Digital Payments Feature - Dashboard Metrics

## Executive Summary Dashboard

### Primary KPIs (Top Row)

| Metric | Definition | Target | Current Status |
|--------|-----------|--------|----------------|
| **Total Users** | All users who signed up for the app | - | 600 |
| **Activation Rate** | % of users with ≥1 successful transaction | >70% | Calculated |
| **Repeat Usage Rate** | % of activated users with ≥2 transactions | >40% | Calculated |
| **Drop-off Rate** | % of users who signed up but never transacted | <30% | Calculated |

### Adoption Metrics

| Metric | Description | Business Impact |
|--------|-------------|-----------------|
| **Activated Users** | Users who completed at least 1 successful transaction | Core adoption metric |
| **Activation Rate** | Percentage of signups that converted to first transaction | Measures onboarding effectiveness |
| **Time to First Transaction** | Average days from signup to first transaction | Lower = better onboarding |
| **First Transaction Success Rate** | % of first transaction attempts that succeeded | Indicates friction in first use |

### Retention Metrics

| Metric | Description | Business Impact |
|--------|-------------|-----------------|
| **7-Day Retention Rate** | % of activated users who transacted again within 7 days | Short-term engagement |
| **30-Day Retention Rate** | % of activated users who transacted again within 30 days | Long-term engagement |
| **Repeat Usage Rate** | % of activated users with ≥2 transactions | Habit formation indicator |
| **Average Days to Second Transaction** | Median time between first and second transaction | Retention speed |

### Funnel Metrics

| Stage | Users | Conversion Rate | Drop-off Rate |
|-------|-------|----------------|---------------|
| **Signup** | 600 | 100% | 0% |
| **First Transaction** | Calculated | Calculated | Calculated |
| **Repeat Transaction** | Calculated | Calculated | Calculated |

### Transaction Metrics

| Metric | Description |
|--------|-------------|
| **Total GMV** | Gross Merchandise Value (sum of all successful transactions) |
| **Average Transaction Value** | Mean transaction amount |
| **Average Transactions per User** | Total transactions / Total users |
| **Average Transactions per Activated User** | Total transactions / Activated users |
| **Transaction Success Rate** | % of transactions that succeeded |

### Segmentation Dashboards

#### By City Tier
- Activation rate by Tier 1, 2, 3 cities
- GMV contribution by city tier
- Repeat usage by city tier

#### By Device Type
- Android vs iOS activation rates
- Device-specific retention metrics
- Transaction patterns by device

#### By Acquisition Channel
- Organic vs Referral vs Paid activation
- Channel-specific retention
- Cost per activated user (for paid)

#### By Payment Method
- UPI vs Wallet vs Card usage
- Success rates by payment method
- Average transaction value by method

## Real-Time Monitoring Metrics

### Daily Metrics
- New signups
- New activations
- Transactions (count and GMV)
- Failed transactions

### Weekly Metrics
- Week-over-week growth in activations
- Retention cohort performance
- Funnel conversion rates

### Monthly Metrics
- Monthly active users (MAU)
- Monthly active transacting users
- Cohort retention curves
- Segment performance trends

## Alert Thresholds

| Metric | Warning Threshold | Critical Threshold |
|--------|------------------|-------------------|
| Activation Rate | <65% | <60% |
| Drop-off Rate | >35% | >40% |
| 7-Day Retention | <25% | <20% |
| Transaction Success Rate | <90% | <85% |

## Dashboard Views

### 1. Executive Dashboard
- High-level KPIs
- Trend charts (7-day, 30-day rolling)
- Top-level insights

### 2. Product Dashboard
- Funnel visualization
- Retention curves
- Segment comparisons
- Time-to-action metrics

### 3. Operations Dashboard
- Transaction success/failure rates
- Payment method performance
- Error analysis
- Support ticket correlation

### 4. Growth Dashboard
- Acquisition channel performance
- Cohort analysis
- Segment growth trends
- Conversion optimization opportunities

## Key Visualizations

1. **Funnel Chart**: Signup → First Transaction → Repeat Transaction
2. **Retention Curve**: 7-day and 30-day retention by cohort
3. **Activation Rate Trend**: Daily/weekly activation rate over time
4. **Segment Comparison**: Side-by-side KPI comparison across segments
5. **Payment Method Distribution**: Pie chart of payment method usage
6. **Geographic Heatmap**: Activation rates by city tier
7. **Time-to-First-Transaction Distribution**: Histogram showing activation speed

## Data Refresh Schedule

- **Real-time**: Transaction success/failure rates
- **Hourly**: User signups and activations
- **Daily**: All aggregated metrics and KPIs
- **Weekly**: Cohort and retention analysis
- **Monthly**: Deep-dive segmentation analysis

## Notes

- All percentages should be displayed with 2 decimal places
- Use color coding: Green (good), Yellow (warning), Red (critical)
- Include period-over-period comparisons where relevant
- Show confidence intervals for small sample sizes
- Enable drill-down capabilities for detailed analysis

