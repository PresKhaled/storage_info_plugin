#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}════════════════════════════════════════${NC}"
echo -e "${BLUE}   Storage Info Plugin - Test Runner   ${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo ""

# Function to print section header
print_header() {
    echo ""
    echo -e "${YELLOW}$1${NC}"
    echo -e "${YELLOW}$(printf '=%.0s' {1..40})${NC}"
}

# Function to check command success
check_status() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ $1 passed${NC}"
        return 0
    else
        echo -e "${RED}❌ $1 failed${NC}"
        return 1
    fi
}

# Counter for failed tests
FAILED=0

# ============================================
# 1. Install Dependencies
# ============================================
print_header "Installing Dependencies"
echo "Running: flutter pub get"
flutter pub get
check_status "Dependencies installation" || ((FAILED++))

# ============================================
# 2. Analyze Code
# ============================================
print_header "Analyzing Code"
echo "Running: flutter analyze"
flutter analyze
check_status "Code analysis" || ((FAILED++))

# ============================================
# 3. Format Check
# ============================================
print_header "Checking Code Format"
echo "Running: dart format --set-exit-if-changed ."
dart format --set-exit-if-changed .
check_status "Code format" || ((FAILED++))

# ============================================
# 4. Unit Tests
# ============================================
print_header "Running Unit Tests"
echo "Running: flutter test"
flutter test
check_status "Unit tests" || ((FAILED++))

# ============================================
# 5. Unit Tests with Coverage
# ============================================
print_header "Running Unit Tests with Coverage"
echo "Running: flutter test --coverage"
flutter test --coverage
check_status "Unit tests with coverage" || ((FAILED++))

if [ -f "coverage/lcov.info" ]; then
    echo -e "${GREEN}✅ Coverage report generated: coverage/lcov.info${NC}"

    # Try to generate HTML report if genhtml is available
    if command -v genhtml &> /dev/null; then
        echo "Generating HTML coverage report..."
        genhtml coverage/lcov.info -o coverage/html --quiet
        echo -e "${GREEN}✅ HTML report: coverage/html/index.html${NC}"
    else
        echo -e "${YELLOW}ℹ️  Install lcov to generate HTML coverage report${NC}"
    fi
fi

# ============================================
# 6. Integration Tests (if device available)
# ============================================
print_header "Checking for Connected Devices"
DEVICES=$(flutter devices 2>&1)

if echo "$DEVICES" | grep -q "No devices detected"; then
    echo -e "${YELLOW}⚠️  No devices detected. Skipping integration tests.${NC}"
    echo -e "${YELLOW}ℹ️  Connect a device or start an emulator to run integration tests.${NC}"
else
    echo -e "${GREEN}✅ Device(s) detected${NC}"
    echo "$DEVICES"

    print_header "Running Integration Tests"
    cd example
    echo "Installing example app dependencies..."
    flutter pub get

    echo ""
    echo "Running integration tests..."
    flutter test integration_test/storage_info_integration_test.dart

    if check_status "Integration tests"; then
        :
    else
        ((FAILED++))
    fi

    cd ..
fi

# ============================================
# Summary
# ============================================
echo ""
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo -e "${BLUE}           Test Summary                 ${NC}"
echo -e "${BLUE}════════════════════════════════════════${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed successfully!${NC}"
    echo ""
    echo -e "${GREEN}You're ready to commit! 🎉${NC}"
    exit 0
else
    echo -e "${RED}❌ $FAILED test(s) failed${NC}"
    echo ""
    echo -e "${RED}Please fix the failing tests before committing.${NC}"
    exit 1
fi
