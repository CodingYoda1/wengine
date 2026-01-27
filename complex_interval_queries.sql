-- Complex Interval Queries with CTEs for Wren-Engine Testing
-- These queries demonstrate interval type support with analytical operations

-- Query 1: Multi-level CTE with interval aggregations
-- Analyzes session patterns by category with percentile calculations
WITH
    session_stats AS (
        SELECT
            "category",
            "event_name",
            "session_duration",
            "duration",
            "response_time",
            AVG("session_duration") OVER (
                PARTITION BY
                    "category"
            ) as avg_category_session,
            COUNT(*) OVER (
                PARTITION BY
                    "category"
            ) as category_count
        FROM "analytics_test"
    ),
    category_summary AS (
        SELECT
            "category",
            COUNT(DISTINCT "event_name") as unique_events,
            AVG("session_duration") as avg_session_seconds,
            AVG("duration") as avg_duration_seconds,
            AVG("response_time") as avg_response_seconds,
            MIN("session_duration") as min_session,
            MAX("session_duration") as max_session
        FROM session_stats
        GROUP BY
            "category"
    ),
    ranked_categories AS (
        SELECT
            *,
            RANK() OVER (
                ORDER BY avg_session_seconds DESC
            ) as session_rank,
            ROUND(avg_session_seconds / 60, 2) as avg_session_minutes
        FROM category_summary
    )
SELECT
    "category",
    unique_events,
    avg_session_minutes,
    ROUND(avg_duration_seconds / 60, 2) as avg_duration_minutes,
    ROUND(avg_response_seconds, 4) as avg_response_seconds,
    min_session,
    max_session,
    session_rank
FROM ranked_categories
ORDER BY session_rank;

-- Query 2: Time-based cohort analysis with interval calculations
-- Groups users by session duration ranges
WITH
    duration_buckets AS (
        SELECT
            "user_id",
            "event_name",
            "session_duration",
            CASE
                WHEN AVG("session_duration") < 1800 THEN 'short' -- < 30 min
                WHEN AVG("session_duration") < 3600 THEN 'medium' -- 30-60 min
                ELSE 'long' -- > 60 min
            END as session_bucket
        FROM "analytics_test"
        GROUP BY
            "user_id",
            "event_name",
            "session_duration"
    ),
    bucket_stats AS (
        SELECT
            session_bucket,
            COUNT(*) as event_count,
            COUNT(DISTINCT "user_id") as unique_users,
            AVG("session_duration") as avg_duration_seconds
        FROM duration_buckets
        GROUP BY
            session_bucket
    )
SELECT
    session_bucket,
    event_count,
    unique_users,
    ROUND(avg_duration_seconds / 60, 2) as avg_duration_minutes,
    ROUND(
        event_count * 100.0 / SUM(event_count) OVER (),
        2
    ) as percentage
FROM bucket_stats
ORDER BY avg_duration_seconds DESC;

-- Query 3: Performance analysis with response time percentiles
-- Identifies slow events and calculates performance metrics
WITH
    event_performance AS (
        SELECT
            "event_name",
            "category",
            "response_time",
            "duration",
            AVG("response_time") as avg_response,
            AVG("duration") as avg_duration,
            COUNT(*) as occurrence_count
        FROM "analytics_test"
        GROUP BY
            "event_name",
            "category",
            "response_time",
            "duration"
    ),
    performance_summary AS (
        SELECT
            "event_name",
            "category",
            occurrence_count,
            avg_response as avg_response_seconds,
            avg_duration as avg_duration_seconds,
            CASE
                WHEN avg_response > 0.3 THEN 'slow'
                WHEN avg_response > 0.15 THEN 'moderate'
                ELSE 'fast'
            END as performance_tier
        FROM event_performance
    )
SELECT
    performance_tier,
    COUNT(*) as event_count,
    AVG(avg_response_seconds) as avg_response,
    AVG(avg_duration_seconds) as avg_duration,
    ROUND(
        AVG(avg_response_seconds) * 1000,
        2
    ) as avg_response_ms
FROM performance_summary
GROUP BY
    performance_tier
ORDER BY avg_response DESC;

-- Query 4: Recursive CTE for session analysis (if supported)
-- Analyzes cumulative session time per user
WITH
    user_sessions AS (
        SELECT
            "user_id",
            "event_name",
            "session_duration",
            "created_at",
            ROW_NUMBER() OVER (
                PARTITION BY
                    "user_id"
                ORDER BY "created_at"
            ) as session_num
        FROM "analytics_test"
    ),
    session_aggregates AS (
        SELECT
            "user_id",
            COUNT(*) as total_sessions,
            AVG("session_duration") as avg_session_seconds,
            SUM(
                CASE
                    WHEN session_num = 1 THEN 1
                    ELSE 0
                END
            ) as first_sessions
        FROM user_sessions
        GROUP BY
            "user_id"
    )
SELECT
    "user_id",
    total_sessions,
    ROUND(avg_session_seconds / 60, 2) as avg_session_minutes,
    first_sessions,
    CASE
        WHEN total_sessions >= 3 THEN 'power_user'
        WHEN total_sessions >= 2 THEN 'regular_user'
        ELSE 'new_user'
    END as user_type
FROM session_aggregates
ORDER BY
    total_sessions DESC,
    avg_session_seconds DESC;

-- Query 5: Complex filtering and aggregation with multiple CTEs
-- Analyzes high-value sessions with long durations
WITH
    high_value_events AS (
        SELECT *
        FROM "analytics_test"
        WHERE
            "value" > 50
            AND "is_active" = true
    ),
    duration_analysis AS (
        SELECT
            "category",
            "event_name",
            AVG("session_duration") as avg_session,
            AVG("duration") as avg_duration,
            AVG("response_time") as avg_response,
            SUM("value") as total_value,
            COUNT(*) as event_count
        FROM high_value_events
        GROUP BY
            "category",
            "event_name"
    ),
    ranked_events AS (
        SELECT
            *,
            RANK() OVER (
                PARTITION BY
                    "category"
                ORDER BY total_value DESC
            ) as value_rank,
            RANK() OVER (
                PARTITION BY
                    "category"
                ORDER BY avg_session DESC
            ) as duration_rank
        FROM duration_analysis
    )
SELECT
    "category",
    "event_name",
    ROUND(avg_session / 60, 2) as avg_session_minutes,
    ROUND(avg_duration / 60, 2) as avg_duration_minutes,
    ROUND(avg_response * 1000, 2) as avg_response_ms,
    total_value,
    event_count,
    value_rank,
    duration_rank
FROM ranked_events
WHERE
    value_rank <= 3
    OR duration_rank <= 3
ORDER BY "category", value_rank;