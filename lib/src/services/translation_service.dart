import 'base_service.dart';

/// Service for translation operations
class TranslationService extends BaseService {
  TranslationService({
    required super.baseUrl,
    required super.authToken,
    required super.authMode,
    required super.httpClient,
    required super.config,
  });

  /// Translate a message
  Future<Map<String, dynamic>> translateMessage({
    required String messageId,
    required String targetLanguage,
    String? sourceLanguage,
  }) async {
    final response = await post(
      '/api/v1/messages/$messageId/translate',
      body: {
        'target_language': targetLanguage,
        if (sourceLanguage != null) 'source_language': sourceLanguage,
      },
    );

    return response;
  }

  /// Detect language of a message
  Future<Map<String, dynamic>> detectLanguage({
    required String messageId,
  }) async {
    final response = await get('/api/v1/messages/$messageId/detect-language');
    return response;
  }

  /// Get supported languages
  Future<List<Map<String, dynamic>>> getSupportedLanguages() async {
    final response = await get('/api/v1/translations/languages');
    return List<Map<String, dynamic>>.from(response['languages'] ?? []);
  }
}
