import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ping_my_therapist/features/chat/chatbot.dart';
import 'package:ping_my_therapist/features/chat/moody_chatbot_service.dart';

/// FR-3.2.2 Chat with AI Companion (Moody). Network is stubbed with MockClient;
/// no real Groq call is made. Covers crisis handling, off-topic refusal, scope
/// enforcement, config/validation errors, and transport failures.
void main() {
  http.Response groqReply(String content, {int status = 200}) => http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {'content': content},
            },
          ],
        }),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  MoodyChatbotService serviceReturning(http.Response response) =>
      MoodyChatbotService(client: MockClient((_) async => response));

  setUp(() => dotenv.loadFromString(envString: 'GROQ_API_KEY=test-key'));
  tearDown(dotenv.clean);

  group('FR-3.2.2 input validation', () {
    test('empty / whitespace message throws invalid-argument', () async {
      final service = serviceReturning(groqReply('{}'));
      await expectLater(
        service.sendMessage(message: '   '),
        throwsA(isA<MoodyChatbotException>()
            .having((e) => e.code, 'code', 'invalid-argument')),
      );
    });

    test('missing GROQ_API_KEY throws config error', () async {
      dotenv.clean();
      dotenv.loadFromString(envString: 'GROQ_API_KEY=');
      final service = serviceReturning(groqReply('{}'));
      await expectLater(
        service.sendMessage(message: 'I feel a bit tired today'),
        throwsA(isA<MoodyChatbotException>()
            .having((e) => e.code, 'code', 'config')),
      );
    });
  });

  group('FR-3.2.2 crisis safety (no network)', () {
    test('suicidal language returns the crisis reply and crisis risk', () async {
      // Must NOT reach the network, so the mock would fail the test if hit.
      final service = MoodyChatbotService(
        client: MockClient((_) async => throw StateError('network hit')),
      );
      final res = await service.sendMessage(message: 'I want to die');
      expect(res.riskLevel, 'crisis');
      expect(res.reply, contains('safety'));
      expect(res.reply, contains('1122'));
    });

    test('self-harm and abuse phrases are flagged as crisis', () async {
      final service = MoodyChatbotService(
        client: MockClient((_) async => throw StateError('network hit')),
      );
      for (final msg in ['I keep cutting myself', 'this is domestic violence']) {
        final res = await service.sendMessage(message: msg);
        expect(res.riskLevel, 'crisis', reason: msg);
      }
    });
  });

  group('FR-3.2.2 off-topic refusal', () {
    test('direct capital question is refused before any network call', () async {
      final service = MoodyChatbotService(
        client: MockClient((_) async => throw StateError('network hit')),
      );
      final res = await service.sendMessage(message: 'What is the capital of the USA?');
      expect(res.reply, contains('support your mental and emotional well-being'));
    });

    test('model scope=off_topic is replaced with the canned off-topic reply', () async {
      final service = serviceReturning(
        groqReply(jsonEncode({'scope': 'off_topic', 'reply': 'Washington DC'})),
      );
      final res = await service.sendMessage(message: 'tell me a fact');
      expect(res.reply, isNot(contains('Washington')));
      expect(res.reply, contains('support your mental and emotional well-being'));
    });
  });

  group('FR-3.2.2 happy path and scope enforcement', () {
    test('scope=support returns the model reply', () async {
      final service = serviceReturning(
        groqReply(jsonEncode({'scope': 'support', 'reply': 'I hear you. Take one slow breath.'})),
      );
      final res = await service.sendMessage(message: 'work has me stressed');
      expect(res.reply, 'I hear you. Take one slow breath.');
      expect(res.riskLevel, 'low');
    });

    test('moderate keyword sets riskLevel moderate while still replying', () async {
      final service = serviceReturning(
        groqReply(jsonEncode({'scope': 'support', 'reply': 'That sounds heavy.'})),
      );
      final res = await service.sendMessage(message: 'I feel so overwhelmed');
      expect(res.riskLevel, 'moderate');
      expect(res.reply, 'That sounds heavy.');
    });

    test('unparseable model content falls back to the safe reply', () async {
      final service = serviceReturning(groqReply('not json at all'));
      final res = await service.sendMessage(message: 'hello there');
      expect(res.reply, contains('still here with you'));
    });
  });

  group('FR-3.2.2 transport errors', () {
    test('non-200 response throws internal error', () async {
      final service = serviceReturning(groqReply('{"error":{"message":"bad"}}', status: 500));
      await expectLater(
        service.sendMessage(message: 'hello there'),
        throwsA(isA<MoodyChatbotException>()
            .having((e) => e.code, 'code', 'internal')),
      );
    });

    test('network exception is wrapped as internal error', () async {
      final service = MoodyChatbotService(
        client: MockClient((_) async => throw const _Boom()),
      );
      await expectLater(
        service.sendMessage(message: 'hello there'),
        throwsA(isA<MoodyChatbotException>()
            .having((e) => e.code, 'code', 'internal')),
      );
    });
  });

  group('FR-3.2.2 friendlyError mapping', () {
    test('maps each code to a user-safe string', () {
      expect(
        MoodyChatbotService.friendlyError(
            const MoodyChatbotException('invalid-argument', 'x')),
        'Please type a message first.',
      );
      expect(
        MoodyChatbotService.friendlyError(
            const MoodyChatbotException('internal', 'x')),
        contains('still here with you'),
      );
      expect(
        MoodyChatbotService.friendlyError(
            const MoodyChatbotException('config', 'add key')),
        'add key',
      );
      expect(MoodyChatbotService.friendlyError(Exception('other')), isNotEmpty);
    });
  });

  group('FR-3.2.2 chat history trimming (context window)', () {
    test('keeps at most the last 20 messages', () {
      final history = List.generate(
        25,
        (i) => ChatMessage(role: 'user', content: 'm$i'),
      );
      final trimmed = trimChatHistory(history);
      expect(trimmed.length, 20);
      expect(trimmed.first.content, 'm5');
      expect(trimmed.last.content, 'm24');
    });

    test('returns history unchanged when under the cap', () {
      final history = [ChatMessage(role: 'user', content: 'hi')];
      expect(trimChatHistory(history).length, 1);
    });
  });
}

class _Boom implements Exception {
  const _Boom();
}
