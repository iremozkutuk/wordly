import 'dart:convert';
import 'package:http/http.dart' as http;

import '../domain/chat_message.dart';
export '../domain/chat_message.dart';

class ChatFailure implements Exception {
  const ChatFailure(this.code);
  final String code;
}

class ChatService {
  ChatService(this.client);
  final http.Client client;

  static Uri endpoint(String address) {
    final uri = Uri.tryParse(address.trim());
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const ChatFailure('address');
    }
    return uri.replace(path: '/chat');
  }

  Future<bool> ready(String address) async {
    try {
      final response = await client
          .get(endpoint(address).replace(path: '/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200 &&
          (jsonDecode(response.body) as Map<String, dynamic>)['status'] ==
              'ready';
    } catch (_) {
      return false;
    }
  }

  Future<ChatMessage> reply({
    required String address,
    required String level,
    required bool corrections,
    required List<ChatMessage> messages,
  }) async {
    final uri = endpoint(address);
    final history = messages.length > 20
        ? messages.sublist(messages.length - 20)
        : messages;
    final firstUser = history.indexWhere((m) => m.role == 'user');
    if (firstUser < 0) throw const ChatFailure('response');
    final response = await client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'level': level,
            if (messages.last.wordQuery != null)
              'word': messages.last.wordQuery,
            'corrections': corrections,
            'messages': history
                .sublist(firstUser)
                .map((m) => {'role': m.role, 'content': m.content})
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 150));
    if (response.statusCode != 200) {
      String? code;
      try {
        code =
            (jsonDecode(response.body) as Map<String, dynamic>)['error']
                as String?;
      } catch (_) {
        /* Non-JSON responses become a connection error. */
      }
      throw ChatFailure(
        const {
              'model_missing',
              'model_unavailable',
              'busy',
              'timeout',
              'response',
            }.contains(code)
            ? code!
            : 'connection',
      );
    }
    try {
      final data =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final content = data['reply'];
      if (content is! String || content.trim().isEmpty) {
        throw const ChatFailure('response');
      }
      final definition = data['definition'];
      if (messages.last.wordQuery != null &&
          definition is! Map<String, dynamic>) {
        throw const ChatFailure('response');
      }
      return ChatMessage(
        'assistant',
        content.trim(),
        definition: definition == null
            ? null
            : WordDefinition.fromJson(definition as Map<String, dynamic>),
      );
    } on Object {
      throw const ChatFailure('response');
    }
  }
}
