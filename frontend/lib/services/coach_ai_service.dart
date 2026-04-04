import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/transaction_model.dart';

/// Backend AI Coach — all HTTP isolated here.
class CoachAiService {
  CoachAiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Override via `--dart-define=NODAL_COACH_URL=https://your.api/chat`
  static const String _url = String.fromEnvironment(
    'NODAL_COACH_URL',
    defaultValue: 'https://httpbin.org/post',
  );

  /// Sends [userMessage] with budget + last 3 transactions in the JSON body.
  Future<String> getAIResponse({
    required String userMessage,
    required double remainingBudget,
    required List<TransactionModel> lastThreeTransactions,
  }) async {
    final uri = Uri.parse(_url);
    final bodyMap = <String, dynamic>{
      'message': userMessage,
      'context': <String, dynamic>{
        'remainingBudget': remainingBudget,
        'recentTransactions': lastThreeTransactions.map((e) => e.toJson()).toList(),
      },
    };

    try {
      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode(bodyMap),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _parseReply(response.body);
      }
      return 'The coach service returned an error (${response.statusCode}). '
          'Remaining budget context was ₹${remainingBudget.round()}.';
    } catch (e, st) {
      // ==========================================
      // TODO: BACKEND — structured logging / crash reporting for coach failures.
      // ==========================================
      debugPrint('CoachAiService error: $e\n$st');
      return 'Could not reach the AI coach. Your remaining budget is '
          '₹${remainingBudget.round()}. Try again when you are online.';
    }
  }

  String _parseReply(String body) {
    if (body.isEmpty) return 'No response from coach.';
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['reply'] is String) return decoded['reply'] as String;
        if (decoded['message'] is String) return decoded['message'] as String;
        // httpbin echoes under "json"
        final inner = decoded['json'];
        if (inner is Map<String, dynamic>) {
          final ctx = inner['context'];
          if (ctx is Map<String, dynamic> && ctx['remainingBudget'] != null) {
            return 'Coach received your message with remaining budget '
                '₹${ctx['remainingBudget']} (echo / placeholder endpoint).';
          }
        }
      }
    } catch (_) {
      /* fall through */
    }
    return body.length > 280 ? '${body.substring(0, 280)}…' : body;
  }
}
