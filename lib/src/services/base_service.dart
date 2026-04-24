import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../exceptions/api_exception.dart';
import '../auth/auth_mode.dart';

/// Base service class with common HTTP functionality
abstract class BaseService {
  final String baseUrl;
  final String authToken;
  final AuthMode authMode;
  final http.Client httpClient;
  final AppMsgrConfig config;

  BaseService({
    required this.baseUrl,
    required this.authToken,
    required this.authMode,
    required this.httpClient,
    required this.config,
  }) {
    // Defense-in-depth against HTTP header injection via a malformed token.
    if (authToken.contains(RegExp(r'[\r\n]'))) {
      throw ArgumentError(
        'authToken must not contain CR/LF characters',
      );
    }
  }

  /// Build headers for requests
  Map<String, String> get headers => {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      };

  /// Make a GET request with retry logic
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: queryParams);

    return _retryRequest(() async {
      final response = await httpClient
          .get(uri, headers: headers)
          .timeout(config.timeout);

      return _handleResponse(response);
    });
  }

  /// Make a POST request with retry logic
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    return _retryRequest(() async {
      final response = await httpClient
          .post(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(config.timeout);

      return _handleResponse(response);
    });
  }

  /// Make a PUT request with retry logic
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    return _retryRequest(() async {
      final response = await httpClient
          .put(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(config.timeout);

      return _handleResponse(response);
    });
  }

  /// Make a PATCH request with retry logic
  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    return _retryRequest(() async {
      final response = await httpClient
          .patch(
            uri,
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(config.timeout);

      return _handleResponse(response);
    });
  }

  /// Make a DELETE request with retry logic
  Future<void> delete(String path, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: queryParams);

    await _retryRequest(() async {
      final response = await httpClient
          .delete(uri, headers: headers)
          .timeout(config.timeout);

      if (response.statusCode >= 400) {
        throw ApiException(
          statusCode: response.statusCode,
          message: _extractError(response),
        );
      }
    });
  }

  /// Retry logic wrapper with exponential backoff for rate limiting
  Future<T> _retryRequest<T>(Future<T> Function() request) async {
    int attempts = 0;
    Exception? lastException;

    while (attempts < config.retryAttempts) {
      try {
        return await request();
      } on ApiException catch (e) {
        // Retry rate limiting (429) and server errors (5xx) with exponential backoff
        if (_shouldRetry(e.statusCode)) {
          lastException = e;
          attempts++;

          if (attempts < config.retryAttempts) {
            final delay = _calculateBackoffDelay(attempts, e.statusCode);
            config.logger?.w(
              'Request failed with ${e.statusCode}, retrying in ${delay.inMilliseconds}ms (attempt $attempts/${config.retryAttempts})'
            );
            await Future.delayed(delay);
            continue;
          }
        }
        rethrow; // Don't retry client errors (4xx except 429)
      } catch (e) {
        // Convert any error to Exception for storage
        lastException = e is Exception ? e : Exception(e.toString());
        attempts++;

        if (attempts < config.retryAttempts) {
          await Future.delayed(config.retryDelay * attempts);
        }
      }
    }

    throw lastException ?? Exception('Request failed after retries');
  }

  /// Determine if a status code should trigger a retry
  bool _shouldRetry(int statusCode) {
    // Retry rate limiting (429) and server errors (500-599)
    return statusCode == 429 || (statusCode >= 500 && statusCode < 600);
  }

  /// Calculate backoff delay with exponential backoff and jitter
  Duration _calculateBackoffDelay(int attempt, int statusCode) {
    if (!config.enableExponentialBackoff) {
      return config.retryDelay * attempt;
    }

    // Exponential backoff: 2^attempt * baseDelay
    final exponentialMs = pow(2, attempt) * config.retryDelay.inMilliseconds;

    // Add jitter (random 0-1000ms) to prevent thundering herd
    final jitterMs = Random().nextInt(1000);

    final totalMs = (exponentialMs + jitterMs).toInt();
    final cappedMs = min(totalMs, config.maxBackoffDelay.inMilliseconds);

    return Duration(milliseconds: cappedMs);
  }

  /// Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      final dynamic decoded;
      try {
        decoded = json.decode(response.body);
      } on FormatException catch (e) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Server returned invalid JSON: ${e.message}',
        );
      }
      if (decoded is! Map<String, dynamic>) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Server returned unexpected JSON shape '
              '(${decoded.runtimeType}); expected object.',
        );
      }
      return decoded;
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: _extractError(response),
    );
  }

  /// Extract error message from response
  String _extractError(http.Response response) {
    try {
      final dynamic body = json.decode(response.body);
      if (body is Map) {
        final errorNode = body['error'];
        if (errorNode is Map && errorNode['message'] is String) {
          return errorNode['message'] as String;
        }
        if (body['message'] is String) {
          return body['message'] as String;
        }
      }
    } catch (_) {
      // Fall through to raw body.
    }
    if (response.body.isEmpty) return 'Unknown error';
    // Truncate raw body so that HTML error pages (nginx 502, Cloudflare)
    // don't dominate logs or exception surfaces.
    const maxLen = 500;
    if (response.body.length <= maxLen) return response.body;
    return '${response.body.substring(0, maxLen)}... [truncated]';
  }
}
