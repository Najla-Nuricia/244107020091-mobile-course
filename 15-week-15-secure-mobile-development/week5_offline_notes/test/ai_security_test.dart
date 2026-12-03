import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week5_offline_notes/ai/ai_service.dart';

class TestAiService extends AiService {
  TestAiService(http.Client client) : super(client: client);

  @override
  Future<String?> readApiKey() async => 'test-key';
}

void main() {
  test('API error tidak membocorkan respons atau kunci', () async {
    final client = MockClient((request) async {
      expect(request.headers['x-goog-api-key'], 'test-key');
      return http.Response('private response test-key', 403);
    });
    final service = TestAiService(client);

    await expectLater(
      service.ask('pertanyaan uji'),
      throwsA(
        predicate<Object>((error) {
          final message = error.toString();
          return message.contains('403') &&
              !message.contains('private response') &&
              !message.contains('test-key');
        }),
      ),
    );
    client.close();
  });
}
