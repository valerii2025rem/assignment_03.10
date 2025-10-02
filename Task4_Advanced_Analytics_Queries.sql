-- Task 4: Advanced SQL Queries for Analytics
-- Telecommunications Provider Database - Advanced Analytics Queries


USE telecom_provider;

-- ==========================================
-- QUERY 1: Customer Lifetime Value Analysis with Multi-Table JOINs and Window Functions
-- Business Question: What is the lifetime value and ranking of customers by revenue, 
-- including their service preferences and payment behavior?
-- ==========================================

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.customer_type,
    c.city,
    c.registration_date,

    -- Revenue calculations using JOINs
    COUNT(DISTINCT s.subscription_id) AS total_subscriptions,
    COUNT(DISTINCT i.invoice_id) AS total_invoices,
    COALESCE(SUM(i.total_amount), 0) AS lifetime_revenue,
    COALESCE(AVG(i.total_amount), 0) AS avg_invoice_amount,

    -- Service type analysis using conditional aggregation
    SUM(CASE WHEN srv.service_type = 'Mobile' THEN i.total_amount ELSE 0 END) AS mobile_revenue,
    SUM(CASE WHEN srv.service_type = 'Internet' THEN i.total_amount ELSE 0 END) AS internet_revenue,
    SUM(CASE WHEN srv.service_type = 'Bundle' THEN i.total_amount ELSE 0 END) AS bundle_revenue,

    -- Window functions for ranking and trend analysis
    RANK() OVER (ORDER BY COALESCE(SUM(i.total_amount), 0) DESC) AS revenue_rank,
    DENSE_RANK() OVER (PARTITION BY c.customer_type ORDER BY COALESCE(SUM(i.total_amount), 0) DESC) AS type_rank,

    -- Calculate customer tenure in months
    TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) AS tenure_months,

    -- Payment behavior analysis
    COUNT(DISTINCT CASE WHEN i.status = 'Paid' THEN i.invoice_id END) AS paid_invoices,
    COUNT(DISTINCT CASE WHEN i.status = 'Overdue' THEN i.invoice_id END) AS overdue_invoices,

    -- Customer value segment using CASE
    CASE 
        WHEN COALESCE(SUM(i.total_amount), 0) >= 500 THEN 'High Value'
        WHEN COALESCE(SUM(i.total_amount), 0) >= 200 THEN 'Medium Value'
        WHEN COALESCE(SUM(i.total_amount), 0) > 0 THEN 'Low Value'
        ELSE 'No Revenue'
    END AS value_segment

FROM Customers c
LEFT JOIN Subscriptions s ON c.customer_id = s.customer_id
LEFT JOIN Services srv ON s.service_id = srv.service_id
LEFT JOIN Invoices i ON c.customer_id = i.customer_id
WHERE c.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_type, c.city, c.registration_date
HAVING lifetime_revenue > 0
ORDER BY lifetime_revenue DESC, tenure_months DESC
LIMIT 20;

/*
Query Logic Explanation:
- Uses LEFT JOINs to connect customers with their subscriptions, services, and invoices
- Employs window functions (RANK, DENSE_RANK) to rank customers by revenue
- Uses conditional aggregation with CASE statements to analyze revenue by service type
- Applies GROUP BY with HAVING to filter customers with revenue
- Provides comprehensive customer lifetime value analysis for business decision making
- Insight: Identifies high-value customers, their preferences, and payment patterns
*/

-- ==========================================
-- QUERY 2: Service Usage Analysis with Correlated Subqueries and Aggregation
-- Business Question: Which services have the highest usage rates and how do they compare 
-- to the average, including identification of heavy users?
-- ==========================================

SELECT 
    s.service_id,
    s.service_name,
    s.service_type,
    s.monthly_fee,

    -- Basic usage statistics
    COUNT(DISTINCT sub.subscription_id) AS total_subscribers,
    COUNT(DISTINCT ur.usage_id) AS total_usage_records,

    -- Data usage analysis with aggregation
    COALESCE(SUM(ur.data_used), 0) AS total_data_gb,
    COALESCE(AVG(ur.data_used), 0) AS avg_daily_data_per_user,
    COALESCE(MAX(ur.data_used), 0) AS max_daily_data_usage,

    -- Minutes and SMS analysis
    COALESCE(SUM(ur.minutes_used), 0) AS total_minutes,
    COALESCE(AVG(ur.minutes_used), 0) AS avg_daily_minutes_per_user,
    COALESCE(SUM(ur.sms_sent), 0) AS total_sms_sent,

    -- Correlated subquery to compare against overall average
    (SELECT AVG(ur2.data_used) 
     FROM Usage_Records ur2 
     JOIN Subscriptions sub2 ON ur2.subscription_id = sub2.subscription_id
     JOIN Services s2 ON sub2.service_id = s2.service_id 
     WHERE s2.service_type = s.service_type) AS service_type_avg_data,

    -- Heavy usage identification using correlated subquery
    (SELECT COUNT(DISTINCT ur3.subscription_id)
     FROM Usage_Records ur3 
     JOIN Subscriptions sub3 ON ur3.subscription_id = sub3.subscription_id
     WHERE sub3.service_id = s.service_id 
     AND ur3.data_used > (
         SELECT AVG(ur4.data_used) * 2 
         FROM Usage_Records ur4 
         JOIN Subscriptions sub4 ON ur4.subscription_id = sub4.subscription_id
         WHERE sub4.service_id = s.service_id
     )) AS heavy_data_users,

    -- Revenue per GB calculation
    CASE 
        WHEN COALESCE(SUM(ur.data_used), 0) > 0 THEN 
            s.monthly_fee / NULLIF(COALESCE(AVG(ur.data_used), 0), 0)
        ELSE s.monthly_fee
    END AS revenue_per_avg_gb,

    -- Usage efficiency rating
    CASE 
        WHEN COALESCE(AVG(ur.data_used), 0) >= 3.0 THEN 'High Usage'
        WHEN COALESCE(AVG(ur.data_used), 0) >= 1.5 THEN 'Medium Usage'
        WHEN COALESCE(AVG(ur.data_used), 0) > 0 THEN 'Low Usage'
        ELSE 'No Usage Data'
    END AS usage_category

FROM Services s
LEFT JOIN Subscriptions sub ON s.service_id = sub.service_id AND sub.status = 'Active'
LEFT JOIN Usage_Records ur ON sub.subscription_id = ur.subscription_id
WHERE s.status = 'Active'
GROUP BY s.service_id, s.service_name, s.service_type, s.monthly_fee
HAVING total_subscribers > 0
ORDER BY total_data_gb DESC, avg_daily_data_per_user DESC;

/*
Query Logic Explanation:
- Uses correlated subqueries to compare service usage against type averages
- Employs complex aggregation functions to calculate usage statistics
- Identifies heavy users through nested subqueries with statistical comparisons
- Uses conditional logic to categorize usage patterns
- Provides insights into service performance and user behavior patterns
- Insight: Reveals which services are most utilized and identifies optimization opportunities
*/

-- ==========================================
-- QUERY 3: Support Ticket Analysis with Advanced CASE Logic and Time-based Grouping
-- Business Question: What is the support performance by agent and department, 
-- including resolution times and workload distribution?
-- ==========================================

SELECT 
    a.department,
    a.agent_id,
    CONCAT(a.first_name, ' ', a.last_name) AS agent_name,

    -- Ticket volume analysis
    COUNT(DISTINCT st.ticket_id) AS total_tickets_assigned,
    COUNT(DISTINCT ta.ticket_id) AS collaborative_tickets,

    -- Resolution analysis using conditional aggregation
    COUNT(DISTINCT CASE WHEN st.status = 'Resolved' THEN st.ticket_id END) AS resolved_tickets,
    COUNT(DISTINCT CASE WHEN st.status = 'Open' THEN st.ticket_id END) AS open_tickets,
    COUNT(DISTINCT CASE WHEN st.status = 'In Progress' THEN st.ticket_id END) AS in_progress_tickets,

    -- Priority distribution using CASE statements
    COUNT(CASE WHEN st.priority = 'Critical' THEN 1 END) AS critical_tickets,
    COUNT(CASE WHEN st.priority = 'High' THEN 1 END) AS high_priority_tickets,
    COUNT(CASE WHEN st.priority = 'Medium' THEN 1 END) AS medium_priority_tickets,
    COUNT(CASE WHEN st.priority = 'Low' THEN 1 END) AS low_priority_tickets,

    -- Resolution time analysis
    AVG(CASE 
        WHEN st.resolved_date IS NOT NULL THEN 
            TIMESTAMPDIFF(HOUR, st.created_date, st.resolved_date)
        ELSE NULL 
    END) AS avg_resolution_hours,

    -- Workload metrics from junction table
    COALESCE(SUM(ta.hours_worked), 0) AS total_hours_worked,
    COALESCE(AVG(ta.hours_worked), 0) AS avg_hours_per_ticket,

    -- Performance metrics using complex CASE logic
    CASE 
        WHEN COUNT(DISTINCT st.ticket_id) = 0 THEN 'No Tickets'
        WHEN (COUNT(DISTINCT CASE WHEN st.status = 'Resolved' THEN st.ticket_id END) * 100.0 / 
              COUNT(DISTINCT st.ticket_id)) >= 90 THEN 'Excellent'
        WHEN (COUNT(DISTINCT CASE WHEN st.status = 'Resolved' THEN st.ticket_id END) * 100.0 / 
              COUNT(DISTINCT st.ticket_id)) >= 75 THEN 'Good'
        WHEN (COUNT(DISTINCT CASE WHEN st.status = 'Resolved' THEN st.ticket_id END) * 100.0 / 
              COUNT(DISTINCT st.ticket_id)) >= 50 THEN 'Average'
        ELSE 'Needs Improvement'
    END AS performance_rating,

    -- Time-based grouping for recent activity
    COUNT(DISTINCT CASE 
        WHEN st.created_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY) 
        THEN st.ticket_id END) AS recent_30_day_tickets,

    -- Agent efficiency calculation
    CASE 
        WHEN COALESCE(SUM(ta.hours_worked), 0) > 0 THEN 
            COUNT(DISTINCT CASE WHEN st.status = 'Resolved' THEN st.ticket_id END) / 
            NULLIF(COALESCE(SUM(ta.hours_worked), 0), 0)
        ELSE 0 
    END AS tickets_resolved_per_hour

FROM Agents a
LEFT JOIN Support_Tickets st ON a.agent_id = st.assigned_agent
LEFT JOIN Ticket_Agents ta ON a.agent_id = ta.agent_id
WHERE a.status = 'Active'
GROUP BY a.department, a.agent_id, a.first_name, a.last_name
HAVING total_tickets_assigned > 0
ORDER BY a.department, performance_rating DESC, total_tickets_assigned DESC;

/*
Query Logic Explanation:
- Uses multiple CASE statements for conditional counting and categorization
- Employs time-based filtering and grouping for trend analysis
- Calculates performance metrics using complex mathematical operations
- Uses HAVING clause to filter agents with actual ticket assignments
- Provides comprehensive support performance analysis for management decisions
- Insight: Identifies top-performing agents and departments needing support
*/

-- ==========================================
-- QUERY 4: Revenue Forecasting with Window Functions and Trend Analysis
-- Business Question: What are the monthly revenue trends and forecasting patterns 
-- by service type and customer segment?
-- ==========================================

SELECT 
    revenue_month,
    service_type,
    customer_type,
    monthly_revenue,

    -- Window functions for trend analysis
    LAG(monthly_revenue, 1) OVER (
        PARTITION BY service_type, customer_type 
        ORDER BY revenue_month
    ) AS previous_month_revenue,

    LAG(monthly_revenue, 12) OVER (
        PARTITION BY service_type, customer_type 
        ORDER BY revenue_month
    ) AS year_ago_revenue,

    -- Growth calculations
    CASE 
        WHEN LAG(monthly_revenue, 1) OVER (
            PARTITION BY service_type, customer_type 
            ORDER BY revenue_month
        ) IS NOT NULL THEN
            ROUND((monthly_revenue - LAG(monthly_revenue, 1) OVER (
                PARTITION BY service_type, customer_type 
                ORDER BY revenue_month
            )) / NULLIF(LAG(monthly_revenue, 1) OVER (
                PARTITION BY service_type, customer_type 
                ORDER BY revenue_month
            ), 0) * 100, 2)
        ELSE NULL
    END AS month_over_month_growth_percent,

    -- Rolling averages using window functions
    AVG(monthly_revenue) OVER (
        PARTITION BY service_type, customer_type 
        ORDER BY revenue_month 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS rolling_3month_avg,

    AVG(monthly_revenue) OVER (
        PARTITION BY service_type, customer_type 
        ORDER BY revenue_month 
        ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
    ) AS rolling_6month_avg,

    -- Ranking within service type
    RANK() OVER (
        PARTITION BY revenue_month 
        ORDER BY monthly_revenue DESC
    ) AS monthly_revenue_rank,

    -- Cumulative revenue
    SUM(monthly_revenue) OVER (
        PARTITION BY service_type, customer_type 
        ORDER BY revenue_month 
        ROWS UNBOUNDED PRECEDING
    ) AS cumulative_revenue,

    -- Trend classification using complex CASE
    CASE 
        WHEN LAG(monthly_revenue, 1) OVER (
            PARTITION BY service_type, customer_type 
            ORDER BY revenue_month
        ) IS NULL THEN 'New'
        WHEN monthly_revenue > LAG(monthly_revenue, 1) OVER (
            PARTITION BY service_type, customer_type 
            ORDER BY revenue_month
        ) * 1.1 THEN 'Strong Growth'
        WHEN monthly_revenue > LAG(monthly_revenue, 1) OVER (
            PARTITION BY service_type, customer_type 
            ORDER BY revenue_month
        ) THEN 'Growth'
        WHEN monthly_revenue > LAG(monthly_revenue, 1) OVER (
            PARTITION BY service_type, customer_type 
            ORDER BY revenue_month
        ) * 0.9 THEN 'Stable'
        ELSE 'Declining'
    END AS trend_category

FROM (
    SELECT 
        DATE_FORMAT(i.invoice_date, '%Y-%m') AS revenue_month,
        srv.service_type,
        c.customer_type,
        SUM(i.total_amount) AS monthly_revenue,
        COUNT(DISTINCT i.customer_id) AS unique_customers,
        COUNT(DISTINCT i.invoice_id) AS invoice_count
    FROM Invoices i
    JOIN Customers c ON i.customer_id = c.customer_id
    JOIN Subscriptions s ON c.customer_id = s.customer_id
    JOIN Services srv ON s.service_id = srv.service_id
    WHERE i.status IN ('Paid', 'Sent')
    AND i.invoice_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH)
    GROUP BY DATE_FORMAT(i.invoice_date, '%Y-%m'), srv.service_type, c.customer_type
) AS monthly_data
ORDER BY service_type, customer_type, revenue_month;

/*
Query Logic Explanation:
- Uses advanced window functions (LAG, AVG, SUM) for trend analysis
- Employs subquery to aggregate monthly revenue data first
- Calculates growth rates and rolling averages for forecasting
- Uses complex CASE statements for trend categorization
- Provides comprehensive revenue trend analysis for strategic planning
- Insight: Identifies growth patterns and seasonal trends for business forecasting
*/

-- ==========================================
-- QUERY 5: Customer Churn Risk Analysis with Correlated Subqueries and Complex Joins
-- Business Question: Which customers are at risk of churning based on usage patterns, 
-- support history, and payment behavior?
-- ==========================================

SELECT 
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.customer_type,
    c.registration_date,
    TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) AS tenure_months,

    -- Subscription analysis
    COUNT(DISTINCT s.subscription_id) AS active_subscriptions,

    -- Usage trend analysis using correlated subqueries
    (SELECT COALESCE(AVG(ur1.data_used), 0)
     FROM Usage_Records ur1 
     JOIN Subscriptions s1 ON ur1.subscription_id = s1.subscription_id
     WHERE s1.customer_id = c.customer_id
     AND ur1.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AS avg_recent_data_usage,

    (SELECT COALESCE(AVG(ur2.data_used), 0)
     FROM Usage_Records ur2 
     JOIN Subscriptions s2 ON ur2.subscription_id = s2.subscription_id
     WHERE s2.customer_id = c.customer_id
     AND ur2.usage_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 60 DAY) 
     AND DATE_SUB(CURDATE(), INTERVAL 31 DAY)) AS avg_previous_data_usage,

    -- Support ticket analysis
    (SELECT COUNT(*)
     FROM Support_Tickets st1
     WHERE st1.customer_id = c.customer_id
     AND st1.created_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) AS recent_support_tickets,

    (SELECT COUNT(*)
     FROM Support_Tickets st2
     WHERE st2.customer_id = c.customer_id
     AND st2.status IN ('Open', 'In Progress')) AS unresolved_tickets,

    -- Payment behavior analysis
    (SELECT COUNT(*)
     FROM Invoices i1
     WHERE i1.customer_id = c.customer_id
     AND i1.status = 'Overdue') AS overdue_invoices,

    (SELECT DATEDIFF(CURDATE(), MAX(p1.payment_date))
     FROM Payments p1
     JOIN Invoices i2 ON p1.invoice_id = i2.invoice_id
     WHERE i2.customer_id = c.customer_id) AS days_since_last_payment,

    -- Usage decline calculation
    CASE 
        WHEN (SELECT COALESCE(AVG(ur2.data_used), 0)
              FROM Usage_Records ur2 
              JOIN Subscriptions s2 ON ur2.subscription_id = s2.subscription_id
              WHERE s2.customer_id = c.customer_id
              AND ur2.usage_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 60 DAY) 
              AND DATE_SUB(CURDATE(), INTERVAL 31 DAY)) > 0
        THEN ROUND(
            ((SELECT COALESCE(AVG(ur1.data_used), 0)
              FROM Usage_Records ur1 
              JOIN Subscriptions s1 ON ur1.subscription_id = s1.subscription_id
              WHERE s1.customer_id = c.customer_id
              AND ur1.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) - 
             (SELECT COALESCE(AVG(ur2.data_used), 0)
              FROM Usage_Records ur2 
              JOIN Subscriptions s2 ON ur2.subscription_id = s2.subscription_id
              WHERE s2.customer_id = c.customer_id
              AND ur2.usage_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 60 DAY) 
              AND DATE_SUB(CURDATE(), INTERVAL 31 DAY))) / 
            NULLIF((SELECT COALESCE(AVG(ur2.data_used), 0)
                   FROM Usage_Records ur2 
                   JOIN Subscriptions s2 ON ur2.subscription_id = s2.subscription_id
                   WHERE s2.customer_id = c.customer_id
                   AND ur2.usage_date BETWEEN DATE_SUB(CURDATE(), INTERVAL 60 DAY) 
                   AND DATE_SUB(CURDATE(), INTERVAL 31 DAY)), 0) * 100, 2)
        ELSE 0
    END AS usage_change_percent,

    -- Churn risk scoring using complex CASE logic
    (CASE WHEN (SELECT COUNT(*) FROM Invoices i WHERE i.customer_id = c.customer_id AND i.status = 'Overdue') > 0 THEN 25 ELSE 0 END +
     CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.created_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) > 2 THEN 20 ELSE 0 END +
     CASE WHEN (SELECT COALESCE(AVG(ur.data_used), 0) FROM Usage_Records ur JOIN Subscriptions sub ON ur.subscription_id = sub.subscription_id WHERE sub.customer_id = c.customer_id AND ur.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) < 1.0 THEN 15 ELSE 0 END +
     CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.status IN ('Open', 'In Progress')) > 0 THEN 20 ELSE 0 END +
     CASE WHEN TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) < 6 THEN 20 ELSE 0 END
    ) AS churn_risk_score,

    -- Risk category classification
    CASE 
        WHEN (CASE WHEN (SELECT COUNT(*) FROM Invoices i WHERE i.customer_id = c.customer_id AND i.status = 'Overdue') > 0 THEN 25 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.created_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) > 2 THEN 20 ELSE 0 END +
              CASE WHEN (SELECT COALESCE(AVG(ur.data_used), 0) FROM Usage_Records ur JOIN Subscriptions sub ON ur.subscription_id = sub.subscription_id WHERE sub.customer_id = c.customer_id AND ur.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) < 1.0 THEN 15 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.status IN ('Open', 'In Progress')) > 0 THEN 20 ELSE 0 END +
              CASE WHEN TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) < 6 THEN 20 ELSE 0 END) >= 60 THEN 'High Risk'
        WHEN (CASE WHEN (SELECT COUNT(*) FROM Invoices i WHERE i.customer_id = c.customer_id AND i.status = 'Overdue') > 0 THEN 25 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.created_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) > 2 THEN 20 ELSE 0 END +
              CASE WHEN (SELECT COALESCE(AVG(ur.data_used), 0) FROM Usage_Records ur JOIN Subscriptions sub ON ur.subscription_id = sub.subscription_id WHERE sub.customer_id = c.customer_id AND ur.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) < 1.0 THEN 15 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.status IN ('Open', 'In Progress')) > 0 THEN 20 ELSE 0 END +
              CASE WHEN TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) < 6 THEN 20 ELSE 0 END) >= 30 THEN 'Medium Risk'
        WHEN (CASE WHEN (SELECT COUNT(*) FROM Invoices i WHERE i.customer_id = c.customer_id AND i.status = 'Overdue') > 0 THEN 25 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.created_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)) > 2 THEN 20 ELSE 0 END +
              CASE WHEN (SELECT COALESCE(AVG(ur.data_used), 0) FROM Usage_Records ur JOIN Subscriptions sub ON ur.subscription_id = sub.subscription_id WHERE sub.customer_id = c.customer_id AND ur.usage_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)) < 1.0 THEN 15 ELSE 0 END +
              CASE WHEN (SELECT COUNT(*) FROM Support_Tickets st WHERE st.customer_id = c.customer_id AND st.status IN ('Open', 'In Progress')) > 0 THEN 20 ELSE 0 END +
              CASE WHEN TIMESTAMPDIFF(MONTH, c.registration_date, CURDATE()) < 6 THEN 20 ELSE 0 END) > 0 THEN 'Low Risk'
        ELSE 'Stable'
    END AS risk_category

FROM Customers c
JOIN Subscriptions s ON c.customer_id = s.customer_id
WHERE c.status = 'Active' AND s.status = 'Active'
GROUP BY c.customer_id, c.first_name, c.last_name, c.customer_type, c.registration_date
ORDER BY churn_risk_score DESC, tenure_months ASC
LIMIT 25;

/*
Query Logic Explanation:
- Uses multiple correlated subqueries for detailed behavioral analysis
- Employs complex CASE statements for churn risk scoring algorithm
- Analyzes usage patterns, support history, and payment behavior
- Calculates percentage changes in usage over time periods
- Provides actionable churn risk assessment for retention strategies
- Insight: Identifies customers most likely to churn for proactive intervention
*/

