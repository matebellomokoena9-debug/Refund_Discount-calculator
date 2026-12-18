
#!/bin/bash

set -e

echo "===================================="
echo "Starting automated calculator tests"
echo "===================================="

# Compile the C program
gcc -std=c11 -Wall -Wextra refund.c -o refund-calculator

# Function to test calculator results
run_test() {
    local name="$1"
    local input="$2"
    local expected="$3"

    echo "Running: $name"

    output=$(printf "%b\n" "$input" | ./refund-calculator)

    if echo "$output" | grep -Fq "FINAL REFUND:         €$expected"; then
        echo "PASS: $name"
    else
        echo "FAIL: $name"
        echo "Expected refund: €$expected"
        echo "$output"
        exit 1
    fi
}

# Test 1: Full refund without discount
run_test "Full refund" \
    "1\nShoes\n100\n1\n0\n1\n100\n0" \
    "100.00"

# Test 2: Refund after a discount
run_test "Discount calculation" \
    "1\nJacket\n100\n1\n20\n1\n100\n0" \
    "80.00"

# Test 3: Partial refund
run_test "Partial refund" \
    "1\nBag\n200\n1\n0\n1\n50\n0" \
    "100.00"

# Test 4: Refund with restocking fee
run_test "Restocking fee" \
    "1\nPhone\n500\n1\n0\n1\n100\n10" \
    "450.00"

# Test 5: No returned products
run_test "No returns" \
    "1\nShirt\n50\n2\n10\n0\n100\n0" \
    "0.00"

# Test 6: Multiple returned quantities
run_test "Multiple quantities" \
    "1\nBooks\n20\n5\n10\n3\n100\n0" \
    "54.00"

# Test 7: Combined discount, refund and fee
run_test "Combined calculation" \
    "1\nLaptop\n1000\n2\n20\n1\n75\n10" \
    "540.00"

echo "===================================="
echo "All 7 tests passed successfully!"
echo "===================================="
