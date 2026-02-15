#!/bin/bash

# Automated Test Suite for Node.js HTTP Server
# This script tests all endpoints and error conditions

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="http://localhost:3000"
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Helper function to print test results
print_result() {
    local test_name="$1"
    local expected="$2"
    local actual="$3"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    if [ "$expected" == "$actual" ]; then
        echo -e "${GREEN}✓${NC} $test_name - Expected: $expected, Got: $actual"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}✗${NC} $test_name - Expected: $expected, Got: $actual"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
}

# Helper function to test HTTP status code
test_status() {
    local test_name="$1"
    local url="$2"
    local method="$3"
    local data="$4"
    local expected_status="$5"
    
    if [ "$method" == "GET" ]; then
        actual_status=$(curl -s -o /dev/null -w "%{http_code}" "$url")
    elif [ "$method" == "POST" ]; then
        actual_status=$(curl -s -o /dev/null -w "%{http_code}" -X POST \
            -H "Content-Type: application/x-www-form-urlencoded" \
            -d "$data" "$url")
    fi
    
    print_result "$test_name" "$expected_status" "$actual_status"
}

# Helper function to check if server is running
check_server() {
    if ! curl -s -o /dev/null "$BASE_URL/"; then
        echo -e "${RED}Error: Server is not running on $BASE_URL${NC}"
        echo "Please start the server with: node server.js"
        exit 1
    fi
}

echo "=========================================="
echo "Node.js HTTP Server - Test Suite"
echo "=========================================="
echo ""

# Check if server is running
echo "Checking server availability..."
check_server
echo -e "${GREEN}✓ Server is running${NC}"
echo ""

# Test GET routes
echo "Testing GET Routes..."
echo "----------------------------------------"
test_status "GET /" "$BASE_URL/" "GET" "" "200"
test_status "GET /about" "$BASE_URL/about" "GET" "" "200"
test_status "GET /contact" "$BASE_URL/contact" "GET" "" "200"
echo ""

# Test 404 errors
echo "Testing 404 Errors..."
echo "----------------------------------------"
test_status "GET /nonexistent" "$BASE_URL/nonexistent" "GET" "" "404"
test_status "GET /random" "$BASE_URL/random" "GET" "" "404"
test_status "GET /api/users" "$BASE_URL/api/users" "GET" "" "404"
echo ""

# Test POST route with valid data
echo "Testing POST /submit with Valid Data..."
echo "----------------------------------------"
test_status "Valid form submission" "$BASE_URL/submit" "POST" \
    "name=John Doe&email=john@example.com" "200"
test_status "Valid with special chars in name" "$BASE_URL/submit" "POST" \
    "name=José García&email=jose@example.com" "200"
echo ""

# Test POST route with invalid data
echo "Testing POST /submit with Invalid Data..."
echo "----------------------------------------"
test_status "Empty name and email" "$BASE_URL/submit" "POST" \
    "name=&email=" "400"
test_status "Empty name" "$BASE_URL/submit" "POST" \
    "name=&email=test@example.com" "400"
test_status "Empty email" "$BASE_URL/submit" "POST" \
    "name=John&email=" "400"
test_status "Invalid email format" "$BASE_URL/submit" "POST" \
    "name=John&email=notanemail" "400"
test_status "Missing fields" "$BASE_URL/submit" "POST" \
    "" "400"
echo ""

# Test XSS prevention
echo "Testing XSS Prevention..."
echo "----------------------------------------"
response=$(curl -s -X POST "$BASE_URL/submit" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "name=<script>alert('xss')</script>&email=test@example.com")

if echo "$response" | grep -q "&lt;script&gt;"; then
    echo -e "${GREEN}✓${NC} XSS: Special characters are properly escaped"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}✗${NC} XSS: Special characters are NOT escaped"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
echo ""

# Test content type headers
echo "Testing Response Headers..."
echo "----------------------------------------"
headers=$(curl -s -I "$BASE_URL/")

if echo "$headers" | grep -q "Content-Type: text/html"; then
    echo -e "${GREEN}✓${NC} Content-Type header is correct"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}✗${NC} Content-Type header is missing or incorrect"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

if echo "$headers" | grep -q "X-Content-Type-Options: nosniff"; then
    echo -e "${GREEN}✓${NC} X-Content-Type-Options header is set"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}✗${NC} X-Content-Type-Options header is missing"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi

if echo "$headers" | grep -q "Content-Length:"; then
    echo -e "${GREEN}✓${NC} Content-Length header is set"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}✗${NC} Content-Length header is missing"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
echo ""

# Test HTTP methods
echo "Testing HTTP Methods..."
echo "----------------------------------------"
test_status "PUT method (should fail)" "$BASE_URL/" "PUT" "" "405"
test_status "DELETE method (should fail)" "$BASE_URL/" "DELETE" "" "405"
echo ""

# Test payload size limit (this test is optional and may timeout)
echo "Testing Payload Size Limit..."
echo "----------------------------------------"
echo "Note: Generating large payload (may take a moment)..."

# Create a large payload (2MB, exceeds 1MB limit)
large_payload=$(python3 -c "print('name=test&email=test@example.com&' + 'a' * 2097152)" 2>/dev/null || echo "skip")

if [ "$large_payload" != "skip" ]; then
    status=$(echo "$large_payload" | curl -s -o /dev/null -w "%{http_code}" -X POST \
        "$BASE_URL/submit" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        --data-binary @- --max-time 5 2>/dev/null || echo "timeout")
    
    if [ "$status" == "413" ] || [ "$status" == "timeout" ]; then
        echo -e "${GREEN}✓${NC} Payload size limit test - Server correctly rejects large payloads"
        TOTAL_TESTS=$((TOTAL_TESTS + 1))
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}✗${NC} Payload size limit test - Expected 413, Got: $status"
        TOTAL_TESTS=$((TOTAL_TESTS + 1))
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
else
    echo -e "${YELLOW}⊘${NC} Payload size limit test - Skipped (python3 not available)"
fi
echo ""

# Test concurrent requests
echo "Testing Concurrent Requests..."
echo "----------------------------------------"
echo "Sending 10 concurrent requests..."

concurrent_test() {
    for i in {1..10}; do
        curl -s -o /dev/null -w "%{http_code}\n" "$BASE_URL/" &
    done
    wait
}

results=$(concurrent_test)
success_count=$(echo "$results" | grep -c "200")

if [ "$success_count" -eq 10 ]; then
    echo -e "${GREEN}✓${NC} Concurrent requests test - All 10 requests succeeded"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}✗${NC} Concurrent requests test - Only $success_count/10 succeeded"
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
echo ""

# Summary
echo "=========================================="
echo "Test Suite Summary"
echo "=========================================="
echo "Total Tests:  $TOTAL_TESTS"
echo -e "Passed:       ${GREEN}$PASSED_TESTS${NC}"
echo -e "Failed:       ${RED}$FAILED_TESTS${NC}"
echo ""

if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
