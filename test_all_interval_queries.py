#!/usr/bin/env python3
"""
Test script for interval type support in wren-engine
Runs multiple CTE queries to verify interval handling capabilities
"""

import requests
import json
import sys
from typing import Dict, Any

# Wren-engine endpoint
WREN_URL = "http://localhost:8000/v3/connector/postgres/query"

# Base payload with exact manifestStr from user
BASE_PAYLOAD = {
    "manifestStr": "ewogICJjYXRhbG9nIjogInRlc3QiLAogICJzY2hlbWEiOiAicHVibGljIiwKICAibW9kZWxzIjogWwogICAgewogICAgICAibmFtZSI6ICJhbmFseXRpY3NfdGVzdCIsCiAgICAgICJ0YWJsZVJlZmVyZW5jZSI6IHsKICAgICAgICAic2NoZW1hIjogInB1YmxpYyIsCiAgICAgICAgInRhYmxlIjogImFuYWx5dGljc190ZXN0IgogICAgICB9LAogICAgICAiY29sdW1ucyI6IFsKICAgICAgICB7CiAgICAgICAgICAibmFtZSI6ICJpZCIsCiAgICAgICAgICAidHlwZSI6ICJJTlRFR0VSIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAiZXZlbnRfbmFtZSIsCiAgICAgICAgICAidHlwZSI6ICJWQVJDSEFSIN2sIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAidXNlcl9pZCIsCiAgICAgICAgICAidHlwZSI6ICJJTlRFR0VSIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwKICAgICAgICAgICJ0eXBlIjogIlRJTUVTVEFNUCIKICAgICAgICB9LAogICAgICAgIHsKICAgICAgICAgICJuYW1lIjogImR1cmF0aW9uIiwKICAgICAgICAgICJ0eXBlIjogIklOVEVSVkFMIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAic2Vzc2lvbl9kdXJhdGlvbiIsCiAgICAgICAgICAidHlwZSI6ICJJTlRFUlZBTCIKICAgICAgICB9LAogICAgICAgIHsKICAgICAgICAgICJuYW1lIjogInJlc3BvbnNlX3RpbWUiLAogICAgICAgICAgInR5cGUiOiAiSU5URVJWQUwiCiAgICAgICAgfSwKICAgICAgICB7CiAgICAgICAgICAibmFtZSI6ICJjYXRlZ29yeSIsCiAgICAgICAgICAidHlwZSI6ICJWQVJDSEFSIN2sIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAidmFsdWUiLAogICAgICAgICAgInR5cGUiOiAiRE9VQkxFIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAiaXNfYWN0aXZlIiwKICAgICAgICAgICJ0eXBlIjogIkJPT0wiCiAgICAgICAgfSwKICAgICAgICB7CiAgICAgICAgICAibmFtZSI6ICJtZXRhZGF0YSIsCiAgICAgICAgICAidHlwZSI6ICJKU09OIgogICAgICAgIH0sCiAgICAgICAgewogICAgICAgICAgIm5hbWUiOiAiY3JlYXRlZF9hdCIsCiAgICAgICAgICAidHlwZSI6ICJUSU1FU1RBTVAiCiAgICAgICAgfQogICAgICBdCiAgICB9CiAgXSwKICAiZGF0YVNvdXJjZSI6ICJwb3N0Z3JlcyIKfQ==",
    "connectionInfo": {
        "host": "192.168.1.4",
        "port": "5433",
        "database": "test",
        "user": "postgres",
        "password": "postgres"
    }
}

# Test queries
QUERIES = {
    "1_simple_select": {
        "description": "Simple SELECT with interval columns",
        "sql": 'SELECT "event_name", "session_duration" FROM "analytics_test" LIMIT 3'
    },
    "2_simple_avg": {
        "description": "Simple AVG on interval",
        "sql": 'SELECT avg("duration") as avg_duration_seconds FROM "analytics_test"'
    },
    "3_multiple_avg": {
        "description": "Multiple AVG on different intervals",
        "sql": 'SELECT avg("duration") as avg_duration, avg("session_duration") as avg_session, avg("response_time") as avg_response FROM "analytics_test"'
    },
    "4_avg_with_groupby": {
        "description": "AVG with GROUP BY",
        "sql": 'SELECT "category", avg("session_duration") as avg_session FROM "analytics_test" GROUP BY "category"'
    },
    "5_min_max_count": {
        "description": "MIN, MAX, COUNT on intervals",
        "sql": 'SELECT MIN("session_duration") as min_session, MAX("session_duration") as max_session, COUNT("session_duration") as count_session FROM "analytics_test"'
    },
    "6_simple_cte": {
        "description": "Simple CTE with AVG",
        "sql": 'WITH stats AS (SELECT "category", avg("session_duration") as avg_session FROM "analytics_test" GROUP BY "category") SELECT * FROM stats ORDER BY avg_session DESC'
    },
    "7_cte_with_window": {
        "description": "CTE with window function",
        "sql": 'WITH session_stats AS (SELECT "category", "event_name", "session_duration", AVG("session_duration") OVER (PARTITION BY "category") as avg_category_session FROM "analytics_test"), category_summary AS (SELECT "category", COUNT(DISTINCT "event_name") as unique_events, AVG("session_duration") as avg_session_seconds, MIN("session_duration") as min_session, MAX("session_duration") as max_session FROM session_stats GROUP BY "category") SELECT "category", unique_events, avg_session_seconds, avg_session_seconds / 60 as avg_session_minutes, min_session, max_session FROM category_summary ORDER BY avg_session_seconds DESC'
    },
    "8_cte_with_case": {
        "description": "CTE with CASE statement on interval AVG",
        "sql": 'WITH duration_analysis AS (SELECT "user_id", "event_name", "category", AVG("session_duration") as avg_session_seconds FROM "analytics_test" GROUP BY "user_id", "event_name", "category"), duration_buckets AS (SELECT "user_id", "event_name", "category", avg_session_seconds, CASE WHEN avg_session_seconds < 1800 THEN \'short\' WHEN avg_session_seconds < 3600 THEN \'medium\' ELSE \'long\' END as session_bucket FROM duration_analysis) SELECT session_bucket, COUNT(*) as event_count FROM duration_buckets GROUP BY session_bucket ORDER BY event_count DESC'
    },
    "9_multi_level_cte": {
        "description": "Multi-level CTE with RANK",
        "sql": 'WITH event_metrics AS (SELECT "category", "event_name", AVG("session_duration") as avg_session_seconds, AVG("duration") as avg_duration_seconds, AVG("response_time") as avg_response_seconds, COUNT(*) as event_count FROM "analytics_test" GROUP BY "category", "event_name"), ranked_metrics AS (SELECT *, RANK() OVER (PARTITION BY "category" ORDER BY avg_session_seconds DESC) as session_rank FROM event_metrics) SELECT "category", "event_name", avg_session_seconds / 60 as avg_session_minutes, avg_duration_seconds / 60 as avg_duration_minutes, avg_response_seconds * 1000 as avg_response_ms, event_count, session_rank FROM ranked_metrics WHERE session_rank <= 2 ORDER BY "category", session_rank'
    },
    "10_where_filter": {
        "description": "WHERE clause with interval comparison",
        "sql": 'SELECT "event_name", "category", avg("session_duration") as avg_session FROM "analytics_test" WHERE "is_active" = true GROUP BY "event_name", "category" HAVING avg("session_duration") > 1800'
    },
    "11_interval_subtraction": {
        "description": "Subtract two interval columns",
        "sql": 'SELECT "event_name", "session_duration", "duration", "session_duration" - "duration" as time_difference FROM "analytics_test" LIMIT 5'
    },
    "12_interval_arithmetic": {
        "description": "Interval arithmetic with AVG",
        "sql": 'SELECT "category", avg("session_duration") as avg_session, avg("duration") as avg_duration, avg("session_duration") - avg("duration") as avg_difference FROM "analytics_test" GROUP BY "category"'
    },
    "13_interval_comparison": {
        "description": "Compare intervals in WHERE clause",
        "sql": 'SELECT "event_name", "session_duration", "duration" FROM "analytics_test" WHERE "session_duration" > "duration" LIMIT 5'
    },
    "14_interval_addition": {
        "description": "Add two interval columns",
        "sql": 'SELECT "event_name", "session_duration", "response_time", "session_duration" + "response_time" as total_time FROM "analytics_test" LIMIT 5'
    },
    "15_complex_interval_calc": {
        "description": "Complex interval calculation with CTE",
        "sql": 'WITH time_analysis AS (SELECT "category", "session_duration", "duration", "response_time", "session_duration" - "duration" as net_session_time FROM "analytics_test") SELECT "category", avg("session_duration") as avg_session, avg("duration") as avg_duration, avg(EXTRACT(EPOCH FROM net_session_time)) as avg_net_time_seconds FROM time_analysis GROUP BY "category" ORDER BY avg_net_time_seconds DESC'
    }
}


def run_query(query_name: str, query_info: Dict[str, str]) -> Dict[str, Any]:
    """Run a single query and return results"""
    payload = BASE_PAYLOAD.copy()
    payload["sql"] = query_info["sql"]
    
    try:
        response = requests.post(WREN_URL, json=payload, timeout=30)
        response.raise_for_status()
        return {
            "success": True,
            "data": response.json(),
            "status_code": response.status_code
        }
    except requests.exceptions.RequestException as e:
        return {
            "success": False,
            "error": str(e),
            "response": response.text if 'response' in locals() else None
        }


def print_separator(char="=", length=80):
    """Print a separator line"""
    print(char * length)


def main():
    """Run all test queries"""
    print_separator()
    print("🧪 INTERVAL TYPE SUPPORT TEST SUITE")
    print_separator()
    print(f"Testing {len(QUERIES)} queries against wren-engine")
    print(f"Endpoint: {WREN_URL}")
    print_separator()
    print()
    
    results = {}
    passed = 0
    failed = 0
    
    for query_name, query_info in QUERIES.items():
        print(f"📊 Test: {query_name}")
        print(f"   Description: {query_info['description']}")
        print(f"   SQL: {query_info['sql'][:100]}{'...' if len(query_info['sql']) > 100 else ''}")
        print()
        
        result = run_query(query_name, query_info)
        results[query_name] = result
        
        if result["success"]:
            passed += 1
            print("   ✅ PASSED")
            data = result["data"]
            
            # Print sample results
            if "data" in data and len(data["data"]) > 0:
                print(f"   Columns: {data.get('columns', [])}")
                print(f"   Rows returned: {len(data['data'])}")
                print(f"   Sample data (first row): {data['data'][0]}")
            else:
                print(f"   Result: {data}")
        else:
            failed += 1
            print("   ❌ FAILED")
            print(f"   Error: {result['error']}")
            if result.get('response'):
                try:
                    error_detail = json.loads(result['response'])
                    print(f"   Error Code: {error_detail.get('errorCode', 'N/A')}")
                    print(f"   Message: {error_detail.get('message', 'N/A')[:200]}")
                except:
                    print(f"   Response: {result['response'][:200]}")
        
        print()
        print_separator("-")
        print()
    
    # Summary
    print_separator("=")
    print("📈 TEST SUMMARY")
    print_separator("=")
    print(f"Total Tests: {len(QUERIES)}")
    print(f"✅ Passed: {passed}")
    print(f"❌ Failed: {failed}")
    print(f"Success Rate: {(passed/len(QUERIES)*100):.1f}%")
    print_separator("=")
    
    # Detailed results
    print()
    print("📋 DETAILED RESULTS:")
    print()
    for query_name, result in results.items():
        status = "✅ PASS" if result["success"] else "❌ FAIL"
        print(f"{status} - {query_name}: {QUERIES[query_name]['description']}")
    
    print()
    print_separator("=")
    
    # Exit code
    sys.exit(0 if failed == 0 else 1)


if __name__ == "__main__":
    main()
