import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'package:ai_chat_assistant/core/errors/app_exceptions.dart';
import 'package:ai_chat_assistant/data/models/ai_provider_model.dart';
import 'package:ai_chat_assistant/data/models/message_model.dart';

/// Remote datasource that communicates with AI provider APIs to generate
/// chat completions.
///
/// Supports two API formats:
/// - **Gemini** (Google Generative Language API): detected when [baseUrl]
///   contains `generativelanguage.googleapis.com`.
/// - **OpenAI-compatible** (OpenAI, Ollama, LM Studio, etc.): used for
///   all other base URLs.
class AiRemoteDataSource {
  /// The HTTP client used for making requests.
  final http.Client _client;

  /// The request timeout duration.
  static const Duration _timeout = Duration(seconds: 30);

  /// Creates an [AiRemoteDataSource] with the given HTTP [client].
  AiRemoteDataSource({required http.Client client}) : _client = client;

  /// Sends the conversation [messages] to the AI [provider] and returns
  /// the generated response text.
  ///
  /// Automatically selects the correct API format based on the provider's
  /// [AIProviderModel.baseUrl].
  ///
  /// Throws:
  /// - [AuthenticationException] on 401 (invalid API key).
  /// - [RateLimitException] on 429 (rate limit exceeded).
  /// - [ServerTimeoutException] when the request exceeds 30 seconds.
  /// - [NetworkException] when there is no network connectivity.
  /// - [InvalidResponseException] on malformed responses or unexpected
  ///   HTTP status codes.
  Future<String> sendMessage(
    List<MessageModel> messages,
    AIProviderModel provider,
  ) async {
    final bool isGemini =
        provider.baseUrl.contains('generativelanguage.googleapis.com');

    try {
      final http.Response response;

      if (isGemini) {
        response = await _sendGeminiRequest(messages, provider);
      } else {
        response = await _sendOpenAIRequest(messages, provider);
      }

      // Handle HTTP error status codes.
      if (response.statusCode == 401) {
        throw const AuthenticationException();
      }
      if (response.statusCode == 429) {
        throw const RateLimitException();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw InvalidResponseException(
          'AI provider returned status ${response.statusCode}: '
          '${response.body}',
        );
      }

      // Parse the successful response.
      return isGemini
          ? _parseGeminiResponse(response.body)
          : _parseOpenAIResponse(response.body);
    } on AppException {
      // Re-throw application exceptions as-is.
      rethrow;
    } on TimeoutException {
      throw const ServerTimeoutException();
    } on SocketException {
      throw const NetworkException();
    } on FormatException {
      throw const InvalidResponseException(
        'Failed to parse AI provider response.',
      );
    } catch (e) {
      throw InvalidResponseException(
        'Unexpected error communicating with AI provider: ${e.toString()}',
      );
    }
  }

  /// Sends a request to the Google Gemini Generative Language API.
  Future<http.Response> _sendGeminiRequest(
    List<MessageModel> messages,
    AIProviderModel provider,
  ) async {
    final url = Uri.parse(
      '${provider.baseUrl}/models/${provider.model}:generateContent'
      '?key=${provider.apiKey}',
    );

    final contents = messages.map((message) {
      // Gemini uses 'model' instead of 'assistant' for AI responses.
      final role = message.role == 'assistant' ? 'model' : message.role;
      return {
        'role': role,
        'parts': [
          {'text': message.content},
        ],
      };
    }).toList();

    final body = jsonEncode({'contents': contents});

    return _client
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        )
        .timeout(_timeout);
  }

  /// Sends a request to an OpenAI-compatible chat completions API.
  Future<http.Response> _sendOpenAIRequest(
    List<MessageModel> messages,
    AIProviderModel provider,
  ) async {
    final url = Uri.parse('${provider.baseUrl}/chat/completions');

    final messageList = messages
        .map((message) => {
              'role': message.role,
              'content': message.content,
            })
        .toList();

    final body = jsonEncode({
      'model': provider.model,
      'messages': messageList,
    });

    return _client
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${provider.apiKey}',
          },
          body: body,
        )
        .timeout(_timeout);
  }

  /// Parses the response body from the OpenAI-compatible API.
  ///
  /// Expects the format: `{"choices": [{"message": {"content": "..."}}]}`.
  String _parseOpenAIResponse(String responseBody) {
    try {
      final json = jsonDecode(responseBody) as Map<String, dynamic>;
      final choices = json['choices'] as List<dynamic>;
      if (choices.isEmpty) {
        throw const InvalidResponseException(
          'AI provider returned an empty choices array.',
        );
      }
      final message = choices[0]['message'] as Map<String, dynamic>;
      final content = message['content'] as String?;
      if (content == null) {
        throw const InvalidResponseException(
          'AI provider response contained no content.',
        );
      }
      return content;
    } on AppException {
      rethrow;
    } catch (e) {
      throw const InvalidResponseException(
        'Failed to parse OpenAI-compatible response.',
      );
    }
  }

  /// Parses the response body from the Google Gemini API.
  ///
  /// Expects the format:
  /// `{"candidates": [{"content": {"parts": [{"text": "..."}]}}]}`.
  String _parseGeminiResponse(String responseBody) {
    try {
      final json = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = json['candidates'] as List<dynamic>;
      if (candidates.isEmpty) {
        throw const InvalidResponseException(
          'Gemini returned an empty candidates array.',
        );
      }
      final content = candidates[0]['content'] as Map<String, dynamic>;
      final parts = content['parts'] as List<dynamic>;
      if (parts.isEmpty) {
        throw const InvalidResponseException(
          'Gemini response contained no parts.',
        );
      }
      final text = parts[0]['text'] as String?;
      if (text == null) {
        throw const InvalidResponseException(
          'Gemini response contained no text.',
        );
      }
      return text;
    } on AppException {
      rethrow;
    } catch (e) {
      throw const InvalidResponseException(
        'Failed to parse Gemini response.',
      );
    }
  }
}
