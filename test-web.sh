
#!/bin/bash

# Stop the script if a command fails
set -e

URL="http://127.0.0.1:8000"

PASSED=0
FAILED=0

echo "========================================"
echo " SHOPPING REFUND CALCULATOR WEB TESTS"
echo "========================================"

# Function to check test results
check_test() {

    if [ "$1" -eq 0 ]; then
        echo "PASS: $2"
        PASSED=$((PASSED + 1))
    else
        echo "FAIL: $2"
        FAILED=$((FAILED + 1))
    fi
}

# Function to test refund calculations
test_refund() {

    local description="$1"
    local data="$2"
    local expected="$3"

    response=$(curl -s -X POST "$URL/calculate" \
        -H "Content-Type: application/json" \
        -d "$data")

    if echo "$response" | python -c '
import json
import sys
import re

data = json.load(sys.stdin)
output = data.get("output", "")
expected = sys.argv[1]

pattern = r"FINAL REFUND:\s*€\s*" + re.escape(expected) + r"(?![\d.])"

sys.exit(0 if re.search(pattern, output) else 1)
' "$expected"; then

        check_test 0 "$description"

    else

        check_test 1 "$description"

    fi
}

# Function to test invalid input
test_invalid() {

    local description="$1"
    local data="$2"

    status=$(curl -s -o /dev/null \
        -w "%{http_code}" \
        -X POST "$URL/calculate" \
        -H "Content-Type: application/json" \
        -d "$data")

    if [ "$status" = "400" ]; then
        check_test 0 "$description"
    else
        check_test 1 "$description"
    fi
}

# Test 1: Website availability
echo ""
echo "Testing website availability..."

status=$(curl -s -o /dev/null \
    -w "%{http_code}" "$URL/")

if [ "$status" = "200" ]; then
    check_test 0 "Website is available"
else
    check_test 1 "Website is available"
fi

# Test 2: Website title
html=$(curl -s "$URL/")

if [[ "$html" == *"Shopping Refund Calculator"* ]]; then
    check_test 0 "Website title is correct"
else
    check_test 1 "Website title is correct"
fi

# Test 3: Normal refund
test_refund "Normal refund" \
'{
    "products": [
        {
            "name": "Shoes",
            "price": 100,
            "quantity": 1,
            "discount": 20,
            "returned": 1,
            "refund": 100,
            "restocking": 0
        }
    ]
}' "80.00"

# Test 4: Partial refund and restocking fee
test_refund "Partial refund with restocking fee" \
'{
    "products": [
        {
            "name": "Laptop",
            "price": 1000,
            "quantity": 2,
            "discount": 20,
            "returned": 1,
            "refund": 75,
            "restocking": 10
        }
    ]
}' "540.00"

# Test 5: No returned products
test_refund "No returned products" \
'{
    "products": [
        {
            "name": "Phone",
            "price": 500,
            "quantity": 1,
            "discount": 10,
            "returned": 0,
            "refund": 100,
            "restocking": 0
        }
    ]
}' "0.00"

# Test 6: Multiple products
test_refund "Multiple products" \
'{
    "products": [
        {
            "name": "Shoes",
            "price": 100,
            "quantity": 1,
            "discount": 20,
            "returned": 1,
            "refund": 100,
            "restocking": 0
        },
        {
            "name": "Jacket",
            "price": 100,
            "quantity": 1,
            "discount": 0,
            "returned": 1,
            "refund": 100,
            "restocking": 0
        }
    ]
}' "180.00"

# Test 7: Invalid returned quantity
test_invalid "Reject invalid returned quantity" \
'{
    "products": [
        {
            "name": "Shoes",
            "price": 100,
            "quantity": 1,
            "discount": 20,
            "returned": 5,
            "refund": 100,
            "restocking": 0
        }
    ]
}'

# Test 8: Invalid discount
test_invalid "Reject invalid discount percentage" \
'{
    "products": [
        {
            "name": "Shoes",
            "price": 100,
            "quantity": 1,
            "discount": 150,
            "returned": 1,
            "refund": 100,
            "restocking": 0
        }
    ]
}'

# Test 9: Invalid endpoint
status=$(curl -s -o /dev/null \
    -w "%{http_code}" "$URL/invalid")

if [ "$status" = "404" ]; then
    check_test 0 "Reject invalid endpoint"
else
    check_test 1 "Reject invalid endpoint"
fi

# Display final test results
echo ""
echo "========================================"
echo "           FINAL TEST RESULTS"
echo "========================================"
echo "Passed: $PASSED"
echo "Failed: $FAILED"
echo "Total:  $((PASSED + FAILED))"
echo "========================================"

if [ "$FAILED" -eq 0 ]; then
    echo "ALL WEB TESTS PASSED!"
    exit 0
else
    echo "SOME WEB TESTS FAILED!"
    exit 1
fi
