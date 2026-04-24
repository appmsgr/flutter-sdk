/// Authentication mode for AppMsgr client
enum AuthMode {
  /// API key authentication (tenant-level)
  /// Uses: Bearer appmsgr_live_xxxxx
  apiKey,

  /// User token authentication (user-level JWT)
  /// Uses: Bearer <jwt_token>
  userToken,
}
