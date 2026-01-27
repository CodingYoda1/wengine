# Complex CTE Query Test for Interval Support

## Simple Test Query (Your Format)

```bash
curl --location 'http://localhost:8000/v3/connector/postgres/query' \
--header 'Content-Type: application/json' \
--data '{
  "sql": "SELECT avg(\"duration\") FROM \"analytics_test\"",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}'
```

## Complex CTE Query #1: Session Analysis by Category

```bash
curl --location 'http://localhost:8000/v3/connector/postgres/query' \
--header 'Content-Type: application/json' \
--data '{
  "sql": "WITH session_stats AS (SELECT \"category\", \"event_name\", \"session_duration\", AVG(\"session_duration\") OVER (PARTITION BY \"category\") as avg_category_session FROM \"analytics_test\"), category_summary AS (SELECT \"category\", COUNT(DISTINCT \"event_name\") as unique_events, AVG(\"session_duration\") as avg_session_seconds, MIN(\"session_duration\") as min_session, MAX(\"session_duration\") as max_session FROM session_stats GROUP BY \"category\") SELECT \"category\", unique_events, ROUND(avg_session_seconds / 60, 2) as avg_session_minutes, min_session, max_session FROM category_summary ORDER BY avg_session_seconds DESC",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}'
```

**Formatted SQL:**
```sql
WITH session_stats AS (
    SELECT 
        "category", 
        "event_name", 
        "session_duration", 
        AVG("session_duration") OVER (PARTITION BY "category") as avg_category_session 
    FROM "analytics_test"
), 
category_summary AS (
    SELECT 
        "category", 
        COUNT(DISTINCT "event_name") as unique_events, 
        AVG("session_duration") as avg_session_seconds, 
        MIN("session_duration") as min_session, 
        MAX("session_duration") as max_session 
    FROM session_stats 
    GROUP BY "category"
) 
SELECT 
    "category", 
    unique_events, 
    ROUND(avg_session_seconds / 60, 2) as avg_session_minutes, 
    min_session, 
    max_session 
FROM category_summary 
ORDER BY avg_session_seconds DESC
```

## Complex CTE Query #2: Duration Bucket Analysis

```bash
curl --location 'http://localhost:8000/v3/connector/postgres/query' \
--header 'Content-Type: application/json' \
--data '{
  "sql": "WITH duration_buckets AS (SELECT \"user_id\", \"event_name\", \"session_duration\", CASE WHEN AVG(\"session_duration\") < 1800 THEN '\''short'\'' WHEN AVG(\"session_duration\") < 3600 THEN '\''medium'\'' ELSE '\''long'\'' END as session_bucket FROM \"analytics_test\" GROUP BY \"user_id\", \"event_name\", \"session_duration\"), bucket_stats AS (SELECT session_bucket, COUNT(*) as event_count, COUNT(DISTINCT \"user_id\") as unique_users, AVG(\"session_duration\") as avg_duration_seconds FROM duration_buckets GROUP BY session_bucket) SELECT session_bucket, event_count, unique_users, ROUND(avg_duration_seconds / 60, 2) as avg_duration_minutes, ROUND(event_count * 100.0 / SUM(event_count) OVER (), 2) as percentage FROM bucket_stats ORDER BY avg_duration_seconds DESC",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}'
```

**Formatted SQL:**
```sql
WITH duration_buckets AS (
    SELECT 
        "user_id", 
        "event_name", 
        "session_duration", 
        CASE 
            WHEN AVG("session_duration") < 1800 THEN 'short'
            WHEN AVG("session_duration") < 3600 THEN 'medium'
            ELSE 'long'
        END as session_bucket 
    FROM "analytics_test" 
    GROUP BY "user_id", "event_name", "session_duration"
), 
bucket_stats AS (
    SELECT 
        session_bucket, 
        COUNT(*) as event_count, 
        COUNT(DISTINCT "user_id") as unique_users, 
        AVG("session_duration") as avg_duration_seconds 
    FROM duration_buckets 
    GROUP BY session_bucket
) 
SELECT 
    session_bucket, 
    event_count, 
    unique_users, 
    ROUND(avg_duration_seconds / 60, 2) as avg_duration_minutes, 
    ROUND(event_count * 100.0 / SUM(event_count) OVER (), 2) as percentage 
FROM bucket_stats 
ORDER BY avg_duration_seconds DESC
```

## Complex CTE Query #3: Multi-Interval Aggregation

```bash
curl --location 'http://localhost:8000/v3/connector/postgres/query' \
--header 'Content-Type: application/json' \
--data '{
  "sql": "WITH event_metrics AS (SELECT \"category\", \"event_name\", AVG(\"session_duration\") as avg_session, AVG(\"duration\") as avg_duration, AVG(\"response_time\") as avg_response, COUNT(*) as event_count FROM \"analytics_test\" GROUP BY \"category\", \"event_name\"), ranked_metrics AS (SELECT *, RANK() OVER (PARTITION BY \"category\" ORDER BY avg_session DESC) as session_rank FROM event_metrics) SELECT \"category\", \"event_name\", ROUND(avg_session / 60, 2) as avg_session_minutes, ROUND(avg_duration / 60, 2) as avg_duration_minutes, ROUND(avg_response * 1000, 2) as avg_response_ms, event_count, session_rank FROM ranked_metrics WHERE session_rank <= 2 ORDER BY \"category\", session_rank",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}'
```

**Formatted SQL:**
```sql
WITH event_metrics AS (
    SELECT 
        "category", 
        "event_name", 
        AVG("session_duration") as avg_session, 
        AVG("duration") as avg_duration, 
        AVG("response_time") as avg_response, 
        COUNT(*) as event_count 
    FROM "analytics_test" 
    GROUP BY "category", "event_name"
), 
ranked_metrics AS (
    SELECT 
        *, 
        RANK() OVER (PARTITION BY "category" ORDER BY avg_session DESC) as session_rank 
    FROM event_metrics
) 
SELECT 
    "category", 
    "event_name", 
    ROUND(avg_session / 60, 2) as avg_session_minutes, 
    ROUND(avg_duration / 60, 2) as avg_duration_minutes, 
    ROUND(avg_response * 1000, 2) as avg_response_ms, 
    event_count, 
    session_rank 
FROM ranked_metrics 
WHERE session_rank <= 2 
ORDER BY "category", session_rank
```

## Notes

- All queries use the **double-quote format** for column names as requested
- The `AVG()` function on interval columns is automatically rewritten to `AVG(EXTRACT(EPOCH FROM column))`
- Results for interval averages are returned in **seconds**
- Use `ROUND(avg_seconds / 60, 2)` to convert to minutes
- Use `ROUND(avg_seconds * 1000, 2)` to convert to milliseconds
