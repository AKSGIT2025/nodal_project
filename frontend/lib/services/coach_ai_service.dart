import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/coach_ai_response.dart';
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
  Future<CoachAiResponse> getAIResponse({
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
      return CoachAiResponse(
        reply: 'The coach service returned an error (${response.statusCode}). '
            'Remaining budget context was ₹${remainingBudget.round()}.',
      );
    } catch (e, st) {
      // ==========================================
      // TODO: BACKEND — structured logging / crash reporting for coach failures.
      // ==========================================
      debugPrint('CoachAiService error: $e\n$st');
      return CoachAiResponse(
        reply: 'Could not reach the AI coach. Your remaining budget is '
            '₹${remainingBudget.round()}. Try again when you are online.',
      );
    }
  }

  CoachAiResponse _parseReply(String body) {
    if (body.isEmpty) {
      return const CoachAiResponse(reply: 'No response from coach.');
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final structured = _tryParseStructured(decoded);
        if (structured != null) return structured;
        if (decoded['message'] is String) {
          return CoachAiResponse(reply: decoded['message'] as String);
        }
        // httpbin echoes under "json"
        final inner = decoded['json'];
        if (inner is Map<String, dynamic>) {
          final nested = _tryParseStructured(inner);
          if (nested != null) return nested;
          final ctx = inner['context'];
          if (ctx is Map<String, dynamic> && ctx['remainingBudget'] != null) {
            return CoachAiResponse(
              reply: 'Coach received your message with remaining budget '
                  '₹${ctx['remainingBudget']} (echo / placeholder endpoint).',
            );
          }
        }
      }
    } catch (_) {
      /* fall through */
    }
    final fallback = body.length > 280 ? '${body.substring(0, 280)}…' : body;
    return CoachAiResponse(reply: fallback);
  }

  CoachAiResponse? _tryParseStructured(Map<String, dynamic> decoded) {
    final reply = decoded['reply'];
    if (reply is! String) return null;

    String? report;
    final rawReport = decoded['report'];
    if (rawReport is String && rawReport.trim().isNotEmpty) {
      report = rawReport;
    } else if (rawReport != null && '$rawReport'.trim().isNotEmpty) {
      report = '$rawReport';
    }

    var chartData = <CoachChartDataPoint>[];
    final rawChart = decoded['chartData'];
    if (rawChart is List) {
      chartData = rawChart
          .whereType<Map>()
          .map((e) => CoachChartDataPoint.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    return CoachAiResponse(reply: reply, report: report, chartData: chartData);
  }
}
