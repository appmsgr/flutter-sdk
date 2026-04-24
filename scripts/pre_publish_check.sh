#!/bin/bash
# Pre-publish validation script for AppMsgr Flutter SDK

set -e

echo "🚀 AppMsgr Flutter SDK - Pre-Publish Validation"
echo "================================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Track overall status
PASSED=0
FAILED=0

# Function to print status
print_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✅ $2${NC}"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}❌ $2${NC}"
        FAILED=$((FAILED + 1))
    fi
}

echo "1️⃣  Checking Dart/Flutter version..."
if flutter --version > /dev/null 2>&1; then
    FLUTTER_VERSION=$(flutter --version | head -n 1)
    echo "   $FLUTTER_VERSION"
    print_status 0 "Flutter is installed"
else
    print_status 1 "Flutter is not installed"
fi
echo ""

echo "2️⃣  Running flutter pub get..."
if flutter pub get > /dev/null 2>&1; then
    print_status 0 "Dependencies resolved"
else
    print_status 1 "Failed to resolve dependencies"
fi
echo ""

echo "3️⃣  Analyzing code with flutter analyze..."
if flutter analyze > /dev/null 2>&1; then
    print_status 0 "No analysis issues found"
else
    print_status 1 "Analysis issues found"
    echo -e "${YELLOW}   Run 'flutter analyze' for details${NC}"
fi
echo ""

echo "4️⃣  Running unit tests..."
TEST_OUTPUT=$(flutter test --exclude-tags=integration 2>&1)
if echo "$TEST_OUTPUT" | grep -q "All tests passed!"; then
    TEST_COUNT=$(echo "$TEST_OUTPUT" | grep -oP '\+\K\d+(?=:)' | tail -1)
    print_status 0 "All $TEST_COUNT unit tests passed"
else
    print_status 1 "Some tests failed"
    echo "$TEST_OUTPUT" | tail -10
fi
echo ""

echo "5️⃣  Checking required files..."
REQUIRED_FILES=("README.md" "CHANGELOG.md" "LICENSE" "pubspec.yaml" "lib/appmsgr_flutter.dart")
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        print_status 0 "$file exists"
    else
        print_status 1 "$file is missing"
    fi
done
echo ""

echo "6️⃣  Validating pubspec.yaml..."
if grep -q "^version:" pubspec.yaml; then
    VERSION=$(grep "^version:" pubspec.yaml | awk '{print $2}')
    print_status 0 "Version: $VERSION"
else
    print_status 1 "Version not found in pubspec.yaml"
fi

if grep -q "^description:" pubspec.yaml; then
    print_status 0 "Description is present"
else
    print_status 1 "Description is missing"
fi

if grep -q "^homepage:" pubspec.yaml; then
    print_status 0 "Homepage is present"
else
    print_status 1 "Homepage is missing"
fi
echo ""

echo "7️⃣  Checking documentation..."
if [ -f "README.md" ] && [ $(wc -l < README.md) -gt 50 ]; then
    print_status 0 "README.md is comprehensive ($(wc -l < README.md) lines)"
else
    print_status 1 "README.md is too short or missing"
fi

if [ -f "CHANGELOG.md" ]; then
    print_status 0 "CHANGELOG.md exists"
else
    print_status 1 "CHANGELOG.md is missing"
fi

if [ -f "example/README.md" ]; then
    print_status 0 "Example documentation exists"
else
    print_status 1 "Example documentation is missing"
fi
echo ""

echo "8️⃣  Running pub publish --dry-run..."
if flutter pub publish --dry-run > /dev/null 2>&1; then
    print_status 0 "Package is valid for publishing"
else
    print_status 1 "Package validation failed"
    echo -e "${YELLOW}   Run 'flutter pub publish --dry-run' for details${NC}"
fi
echo ""

echo "9️⃣  Checking example app..."
if [ -d "example" ] && [ -f "example/pubspec.yaml" ]; then
    print_status 0 "Example app exists"
    cd example
    if flutter pub get > /dev/null 2>&1; then
        print_status 0 "Example dependencies resolved"
    else
        print_status 1 "Example dependencies failed"
    fi
    cd ..
else
    print_status 1 "Example app is missing"
fi
echo ""

echo "================================================"
echo "📊 Validation Summary"
echo "================================================"
echo -e "${GREEN}✅ Passed: $PASSED${NC}"
echo -e "${RED}❌ Failed: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All checks passed! Ready to publish!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Review CHANGELOG.md"
    echo "  2. Verify version number in pubspec.yaml"
    echo "  3. Create git tag: git tag -a v$VERSION -m 'Release v$VERSION'"
    echo "  4. Push tag: git push origin v$VERSION"
    echo "  5. Publish: flutter pub publish"
    echo ""

    # Optional: Run integration tests if API key is provided
    if [ ! -z "$APPMSGR_API_KEY" ]; then
        echo "🔗 Running integration tests against real API..."
        if flutter test test/integration/ --dart-define=APPMSGR_API_KEY=$APPMSGR_API_KEY; then
            echo -e "${GREEN}✅ Integration tests passed!${NC}"
        else
            echo -e "${YELLOW}⚠️  Integration tests failed (this is optional for publishing)${NC}"
        fi
    else
        echo -e "${YELLOW}ℹ️  Skipping integration tests (set APPMSGR_API_KEY to run them)${NC}"
    fi

    exit 0
else
    echo -e "${RED}❌ Some checks failed. Please fix them before publishing.${NC}"
    exit 1
fi
