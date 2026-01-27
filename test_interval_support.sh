#!/bin/bash

# Test script for interval type support in wren-engine
# Tests both JSON serialization fix and AVG() function support

set -e

WREN_URL="http://localhost:8000/v3/connector/postgres/query"
PG_HOST="192.168.1.4"
PG_PORT="5433"

# Base64 encoded MDL
MDL_BASE64="eyJjYXRhbG9nIjogInRlc3QiLCAic2NoZW1hIjogInB1YmxpYyIsICJtb2RlbHMiOiBbeyJuYW1lIjogImFuYWx5dGljc190ZXN0IiwgInRhYmxlUmVmZXJlbmNlIjogeyJzY2hlbWEiOiAicHVibGljIiwgInRhYmxlIjogImFuYWx5dGljc190ZXN0In0sICJjb2x1bW5zIjogW3sibmFtZSI6ICJpZCIsICJ0eXBlIjogIklOVEVHRVIifSwgeyJuYW1lIjogImV2ZW50X25hbWUiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ1c2VyX2lkIiwgInR5cGUiOiAiSU5URUdFUiJ9LCB7Im5hbWUiOiAiZXZlbnRfdGltZXN0YW1wIiwgInR5cGUiOiAiVElNRVNUQU1QIn0sIHsibmFtZSI6ICJkdXJhdGlvbiIsICJ0eXBlIjogIklOVEVSVkFMIn0sIHsibmFtZSI6ICJzZXNzaW9uX2R1cmF0aW9uIiwgInR5cGUiOiAiSU5URVJWQUwifSwgeyJuYW1lIjogInJlc3BvbnNlX3RpbWUiLCAidHlwZSI6ICJJTlRFUlZBTCJ9LCB7Im5hbWUiOiAiY2F0ZWdvcnkiLCAidHlwZSI6ICJWQVJDSEFSIN0sIHsibmFtZSI6ICJ2YWx1ZSIsICJ0eXBlIjogIkRPVUJMRSJ9LCB7Im5hbWUiOiAiaXNfYWN0aXZlIiwgInR5cGUiOiAiQk9PTCJ9LCB7Im5hbWUiOiAibWV0YWRhdGEiLCAidHlwZSI6ICJKU09OIn0sIHsibmFtZSI6ICJjcmVhdGVkX2F0IiwgInR5cGUiOiAiVElNRVNUQU1QIn1dfV0sICJkYXRhU291cmNlIjogInBvc3RncmVzIn0="

echo "🧪 Testing Interval Type Support in Wren-Engine"
echo "=============================================="
echo ""

# Test 1: Simple SELECT (JSON Serialization)
echo "Test 1: Simple SELECT with interval columns"
echo "SQL: SELECT event_name, session_duration FROM analytics_test LIMIT 3"
echo ""

RESPONSE=$(curl -s --location "$WREN_URL" \
--header 'Content-Type: application/json' \
--data "{
  \"sql\": \"SELECT event_name, session_duration FROM analytics_test LIMIT 3\",
  \"manifestStr\": \"$MDL_BASE64\",
  \"connectionInfo\": {
    \"host\": \"$PG_HOST\",
    \"port\": \"$PG_PORT\",
    \"database\": \"test\",
    \"user\": \"postgres\",
    \"password\": \"postgres\"
  }
}")

if echo "$RESPONSE" | grep -q "errorCode"; then
    echo "❌ FAILED: JSON Serialization test"
    echo "$RESPONSE" | jq '.'
    exit 1
else
    echo "✅ PASSED: JSON Serialization working"
    echo "$RESPONSE" | jq '.data[:3]'
fi

echo ""
echo "---"
echo ""

# Test 2: AVG() Function
echo "Test 2: AVG() on interval column"
echo "SQL: SELECT AVG(session_duration) as avg_session FROM analytics_test"
echo ""

RESPONSE=$(curl -s --location "$WREN_URL" \
--header 'Content-Type: application/json' \
--data "{
  \"sql\": \"SELECT AVG(session_duration) as avg_session FROM analytics_test\",
  \"manifestStr\": \"$MDL_BASE64\",
  \"connectionInfo\": {
    \"host\": \"$PG_HOST\",
    \"port\": \"$PG_PORT\",
    \"database\": \"test\",
    \"user\": \"postgres\",
    \"password\": \"postgres\"
  }
}")

if echo "$RESPONSE" | grep -q "errorCode"; then
    echo "❌ FAILED: AVG() function test"
    echo "$RESPONSE" | jq '.'
    exit 1
else
    echo "✅ PASSED: AVG() function working"
    echo "Average session duration (in seconds):"
    echo "$RESPONSE" | jq '.data[0][0]'
fi

echo ""
echo "---"
echo ""

# Test 3: Complex Analytical Query
echo "Test 3: Complex analytical query with GROUP BY"
echo "SQL: SELECT category, COUNT(*) as count, AVG(session_duration) as avg_session FROM analytics_test GROUP BY category"
echo ""

RESPONSE=$(curl -s --location "$WREN_URL" \
--header 'Content-Type: application/json' \
--data "{
  \"sql\": \"SELECT category, COUNT(*) as count, AVG(session_duration) as avg_session FROM analytics_test GROUP BY category ORDER BY avg_session DESC\",
  \"manifestStr\": \"$MDL_BASE64\",
  \"connectionInfo\": {
    \"host\": \"$PG_HOST\",
    \"port\": \"$PG_PORT\",
    \"database\": \"test\",
    \"user\": \"postgres\",
    \"password\": \"postgres\"
  }
}")

if echo "$RESPONSE" | grep -q "errorCode"; then
    echo "❌ FAILED: Complex query test"
    echo "$RESPONSE" | jq '.'
    exit 1
else
    echo "✅ PASSED: Complex analytical query working"
    echo "$RESPONSE" | jq '.data'
fi

echo ""
echo "=============================================="
echo "🎉 All tests passed! Interval support is working correctly."
echo ""
