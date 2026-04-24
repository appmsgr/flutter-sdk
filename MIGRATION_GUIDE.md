# AppMsgr Flutter SDK - Migration Guide

## User Token Authentication Support (v2.0.0)

The AppMsgr Flutter SDK now supports **dual authentication modes**:
- **API Key Mode**: Tenant-level authentication (original)
- **User Token Mode**: User-level JWT authentication (new)

### What Changed?

1. **New constructors** for better clarity:
   - `AppMsgrClient.withApiKey()` - For tenant-level API keys
   - `AppMsgrClient.withUserToken()` - For user-level JWT tokens

2. **Legacy constructor** is now deprecated:
   - `AppMsgrClient(apiKey: ...)` still works but will show deprecation warning

3. **Internal changes**:
   - `BaseService` now uses `authToken` instead of `apiKey`
   - All services updated to support both auth modes

### Migration Examples

#### For Tenant-Level Authentication (API Keys)

**Before:**
```dart
final client = AppMsgrClient(
  apiKey: 'appmsgr_live_xxxxx',
);
```

**After:**
```dart
final client = AppMsgrClient.withApiKey(
  apiKey: 'appmsgr_live_xxxxx',
);
```

#### For User-Level Authentication (NEW - JWT Tokens)

```dart
// Get JWT token from your GraphQL backend
final userToken = await yourGraphQLClient.query(
  appmsgrApiKeyQuery,
  variables: {'userId': currentUserId},
);

// Initialize SDK with user token
final client = AppMsgrClient.withUserToken(
  userToken: userToken,
  baseUrl: 'https://api.appmsgr.com', // Optional
);

// Use as normal - all operations are now user-scoped
await client.messages.sendMessage(
  channelId: 'channel-id',
  content: 'Hello from user!',
);
```

### Breaking Changes

**None!** The legacy constructor still works. Only deprecation warnings will appear.

### Recommended Actions

1. **If using API keys**: Update to `AppMsgrClient.withApiKey()` to avoid deprecation warnings
2. **If implementing user auth**: Use `AppMsgrClient.withUserToken()` for user-level operations

### Authentication Flow for User Tokens

```
┌─────────────┐
│ Flutter App │
└─────┬───────┘
      │
      │ 1. Query GraphQL for user token
      ▼
┌─────────────────────┐
│ Your GraphQL Server │
└─────┬───────────────┘
      │
      │ 2. Returns JWT token
      ▼
┌─────────────────────┐
│ AppMsgr SDK (init)  │
└─────┬───────────────┘
      │
      │ 3. All API calls use Bearer JWT
      ▼
┌─────────────────┐
│ AppMsgr API     │
└─────────────────┘
```

### Example: Game Backend Integration

```dart
import 'package:appmsgr_flutter/appmsgr_flutter.dart';

class ChatService {
  late AppMsgrClient _appmsgr;

  Future<void> initialize(String userId) async {
    // Get user token from GraphQL backend
    final token = await _graphQL.query(
      appmsgrApiKeyQuery,
      variables: {'userId': userId},
    );

    // Initialize AppMsgr SDK with user token
    _appmsgr = AppMsgrClient.withUserToken(
      userToken: token,
    );

    debugPrint('AppMsgr SDK initialized for user: $userId');
  }

  Future<void> sendMessage(String channelId, String message) async {
    await _appmsgr.messages.sendMessage(
      channelId: channelId,
      content: message,
    );
  }
}
```

### FAQ

**Q: Do I need to update my code?**
A: Not immediately. The old constructor still works but is deprecated.

**Q: What's the difference between API key and user token?**
A:
- **API Key**: Tenant-level, all operations on behalf of the tenant
- **User Token**: User-level JWT, operations scoped to specific user

**Q: Can I switch between modes?**
A: Create separate client instances for different auth modes.

**Q: Will this break my existing code?**
A: No! The old constructor is deprecated but still functional.

### Support

For issues or questions:
- GitHub Issues: https://github.com/appmsgr/flutter-sdk/issues
- Documentation: https://docs.appmsgr.com
