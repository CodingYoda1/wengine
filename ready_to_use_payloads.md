# Ready-to-Use JSON Payloads for Interval CTE Queries

## Base Configuration
```json
{
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}
```

---

## Query 1: Simple AVG

```json
{
  "sql": "SELECT avg(\"duration\") as avg_duration_seconds FROM \"analytics_test\"",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}
```

---

## Query 2: Session Analysis CTE

```json
{
  "sql": "WITH session_stats AS (SELECT \"category\", \"event_name\", \"session_duration\", AVG(\"session_duration\") OVER (PARTITION BY \"category\") as avg_category_session FROM \"analytics_test\"), category_summary AS (SELECT \"category\", COUNT(DISTINCT \"event_name\") as unique_events, AVG(\"session_duration\") as avg_session_seconds, MIN(\"session_duration\") as min_session, MAX(\"session_duration\") as max_session FROM session_stats GROUP BY \"category\") SELECT \"category\", unique_events, avg_session_seconds, avg_session_seconds / 60 as avg_session_minutes, min_session, max_session FROM category_summary ORDER BY avg_session_seconds DESC",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}
```

---

## Query 3: Duration Buckets CTE

```json
{
  "sql": "WITH duration_analysis AS (SELECT \"user_id\", \"event_name\", \"category\", AVG(\"session_duration\") as avg_session_seconds FROM \"analytics_test\" GROUP BY \"user_id\", \"event_name\", \"category\"), duration_buckets AS (SELECT \"user_id\", \"event_name\", \"category\", avg_session_seconds, CASE WHEN avg_session_seconds < 1800 THEN 'short' WHEN avg_session_seconds < 3600 THEN 'medium' ELSE 'long' END as session_bucket FROM duration_analysis), bucket_stats AS (SELECT session_bucket, COUNT(*) as event_count, COUNT(DISTINCT \"user_id\") as unique_users, AVG(avg_session_seconds) as avg_duration_seconds FROM duration_buckets GROUP BY session_bucket) SELECT session_bucket, event_count, unique_users, avg_duration_seconds, avg_duration_seconds / 60 as avg_duration_minutes, event_count * 100.0 / SUM(event_count) OVER () as percentage FROM bucket_stats ORDER BY avg_duration_seconds DESC",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}
```

---

## Query 4: Multi-Interval Metrics CTE

```json
{
  "sql": "WITH event_metrics AS (SELECT \"category\", \"event_name\", AVG(\"session_duration\") as avg_session_seconds, AVG(\"duration\") as avg_duration_seconds, AVG(\"response_time\") as avg_response_seconds, COUNT(*) as event_count FROM \"analytics_test\" GROUP BY \"category\", \"event_name\"), ranked_metrics AS (SELECT *, RANK() OVER (PARTITION BY \"category\" ORDER BY avg_session_seconds DESC) as session_rank FROM event_metrics) SELECT \"category\", \"event_name\", avg_session_seconds / 60 as avg_session_minutes, avg_duration_seconds / 60 as avg_duration_minutes, avg_response_seconds * 1000 as avg_response_ms, event_count, session_rank FROM ranked_metrics WHERE session_rank <= 2 ORDER BY \"category\", session_rank",
  "manifestStr": "eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0=",
  "connectionInfo": {
    "host": "192.168.1.4",
    "port": "5433",
    "database": "test",
    "user": "postgres",
    "password": "postgres"
  }
}
```

---

## Key Changes from Original Queries

### ❌ Don't Use:
```sql
ROUND(avg_session_seconds / 60, 2)  -- ROUND doesn't work on intervals
```

### ✅ Use Instead:
```sql
avg_session_seconds / 60  -- Division works after AVG converts to seconds
```

### Conversion Reference:
- **Seconds to Minutes**: `interval_seconds / 60`
- **Seconds to Hours**: `interval_seconds / 3600`
- **Seconds to Milliseconds**: `interval_seconds * 1000`

All `AVG(interval_column)` automatically converts to seconds via the IntervalRewriter!
