import 'package:ping_my_therapist/features/chat/user_data_service.dart';

final UserDataService _userDataService = UserDataService();

Future<Map<String, dynamic>> getUserData() async {
  try {
    final response = await _userDataService.getUserData();
    return {
      'name': response['name'] ?? 'User',
      'age': response['age'] ?? '',
      'occupation': response['occupation'] ?? '',
    };
  } catch (_) {
    return {'name': 'User', 'age': '', 'occupation': ''};
  }
}

class ChatMessage {
  final String role;
  final String content;
  final DateTime timestamp;

  ChatMessage({required this.role, required this.content, DateTime? timestamp})
    : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
  };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
    role: json['role'],
    content: json['content'],
    timestamp: DateTime.parse(json['timestamp']),
  );

  @override
  String toString() => '${role == "user" ? "User" : "Assistant"}: $content';
}

List<ChatMessage> trimChatHistory(List<ChatMessage> history) {
  const maxLen = 20;
  if (history.length <= maxLen) return history;
  return history.sublist(history.length - maxLen);
}
