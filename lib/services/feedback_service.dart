import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/platform_module.dart';

const List<String> feedbackTopics = [
  'Bug or question issue',
  'Missing feature or module',
  'General feedback',
  'Subject Module',
  'Other',
];

final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateFeedback({
  required String name,
  required String email,
  required String? topic,
  required String message,
}) {
  final cleanName = name.trim();
  final cleanEmail = email.trim();
  final cleanMessage = message.trim();

  if (cleanName.isEmpty) return 'Name is required.';
  if (cleanName.length > 100) return 'Name must be 100 characters or fewer.';
  if (!_emailRegex.hasMatch(cleanEmail) || cleanEmail.length > 254) {
    return 'Enter a valid email address.';
  }
  if (topic == null || !feedbackTopics.contains(topic)) {
    return 'Please select a feedback topic.';
  }
  if (cleanMessage.length < 10) {
    return 'Message must be at least 10 characters.';
  }
  if (cleanMessage.length > 5000) {
    return 'Message must be 5000 characters or fewer.';
  }
  return null;
}

class FeedbackSubmitResult {
  const FeedbackSubmitResult({required this.ok, this.error});
  final bool ok;
  final String? error;
}

Future<FeedbackSubmitResult> submitFeedback({
  required String name,
  required String email,
  required String topic,
  required String message,
}) async {
  try {
    final response = await http
        .post(
          Uri.parse(AppLinks.feedbackApiUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name.trim(),
            'email': email.trim(),
            'topic': topic,
            'message': message.trim(),
            'company': '',
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return const FeedbackSubmitResult(ok: true);
    }

    String err = 'Something went wrong while sending your feedback.';
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (decoded['error'] is String) {
        err = decoded['error'] as String;
      }
    } catch (_) {}
    return FeedbackSubmitResult(ok: false, error: err);
  } catch (_) {
    return const FeedbackSubmitResult(
      ok: false,
      error: 'Network error while sending your feedback.',
    );
  }
}
