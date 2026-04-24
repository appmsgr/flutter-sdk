# Integration Tests

This directory contains integration tests that run against the real AppMsgr API at `https://api.appmsgr.com`.

## Prerequisites

1. **Valid API Key**: You need a valid AppMsgr API key
2. **Network Connection**: Tests require internet access to api.appmsgr.com
3. **Test Tenant**: The API key should be for a test tenant (not production)

## Getting an API Key

### For Development/Testing:

1. Go to https://dashboard.appmsgr.com
2. Sign in or create an account
3. Navigate to Settings → API Keys
4. Create a new API key with name "Flutter SDK Integration Tests"
5. Copy the generated API key

### For CI/CD:

Set the API key as a secret environment variable in your CI/CD system.

## Running Integration Tests

### Run all tests (unit + integration):

```bash
cd sdks/flutter
flutter test --dart-define=APPMSGR_API_KEY=your_api_key_here
```

### Run only integration tests:

```bash
flutter test test/integration/ --dart-define=APPMSGR_API_KEY=your_api_key_here
```

### Run only unit tests (skip integration):

```bash
flutter test --exclude-tags=integration
```

## What Gets Tested

The integration tests verify:

1. **Channel Operations**:
   - Create channel
   - Get channel details
   - List channels
   - Archive channel
   - Delete channel (cleanup)

2. **Message Operations**:
   - Send message
   - Get message
   - List messages with pagination
   - Update message
   - Delete message

3. **Reaction Operations**:
   - Add reaction
   - Get reactions
   - Remove reaction

4. **Error Handling**:
   - Invalid API key rejection
   - Network timeout handling
   - 404 error handling

## Test Data Cleanup

Integration tests automatically clean up after themselves by:
- Deleting created test channels in `tearDownAll()`
- Using unique names with timestamps to avoid conflicts

## CI/CD Integration

Example GitHub Actions workflow:

```yaml
name: Integration Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - name: Run Integration Tests
        env:
          APPMSGR_API_KEY: ${{ secrets.APPMSGR_TEST_API_KEY }}
        run: flutter test --dart-define=APPMSGR_API_KEY=$APPMSGR_API_KEY
```

## Troubleshooting

### "Skipping integration tests - APPMSGR_API_KEY not set"

The API key wasn't provided. Make sure you're using `--dart-define` flag:

```bash
flutter test --dart-define=APPMSGR_API_KEY=your_key
```

### "ApiException: 401 Unauthorized"

Your API key is invalid or expired. Generate a new one from the dashboard.

### "ApiException: 404 Not Found"

The test is trying to access a resource that doesn't exist. This could happen if:
- Previous test cleanup failed
- Tests are running out of order
- API endpoint has changed

### Tests timeout

- Check your internet connection
- Verify api.appmsgr.com is accessible
- Increase timeout in test configuration if needed

## Best Practices

1. **Use Test Tenant**: Never run integration tests against production data
2. **Rate Limiting**: Be aware of API rate limits when running tests frequently
3. **Cleanup**: Always cleanup test data in `tearDownAll()`
4. **Isolation**: Each test should be independent and not rely on other tests
5. **Idempotency**: Tests should be able to run multiple times safely

## Security Notes

⚠️ **Never commit API keys to version control**

- Use environment variables or CI/CD secrets
- Add `.env` files to `.gitignore`
- Rotate API keys periodically
- Use separate API keys for testing vs production
