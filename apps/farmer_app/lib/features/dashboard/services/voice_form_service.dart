import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/post_job_form_state.dart';

class VoiceFormService {
  static const String webhookUrl = String.fromEnvironment('VOICE_WEBHOOK_URL');

  final Dio _dio;
  final String _endpoint;
  bool _requestInFlight = false;

  VoiceFormService({Dio? dio, String? endpoint})
    : _endpoint = endpoint ?? webhookUrl,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 25),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          );

  /// Sends speech transcript to n8n workflow and parses the extracted job fields
  Future<Map<String, dynamic>> parseVoiceInput(
    String transcript, {
    String locale = 'en_IN',
    CancelToken? cancelToken,
  }) async {
    if (_requestInFlight) {
      throw StateError('A voice request is already being processed.');
    }
    final text = transcript.trim();
    if (text.isEmpty) throw ArgumentError('Please provide your job details.');
    if (!const ['en_IN', 'mr_IN', 'hi_IN'].contains(locale)) {
      throw ArgumentError('Unsupported voice language.');
    }
    final uri = Uri.tryParse(_endpoint);
    if (uri == null || !uri.hasAuthority || uri.scheme != 'https') {
      throw StateError(
        'Voice service is not configured with an HTTPS endpoint.',
      );
    }
    _requestInFlight = true;
    try {
      final payload = {
        'transcript': text,
        'text': text,
        'message': text,
        'language': locale.split('_').first,
        'source': 'farmer_app_voice',
        'timestamp': DateTime.now().toIso8601String(),
      };

      final response = await _dio.post(
        _endpoint,
        data: payload,
        cancelToken: cancelToken,
      );

      if (response.data == null) {
        return {};
      }

      dynamic data = response.data;
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {
          throw const FormatException('Voice service returned invalid JSON.');
        }
      }

      if (data is List && data.isNotEmpty) {
        data = data.first;
      }

      if (data is Map<String, dynamic>) {
        if (data['success'] == false || data.containsKey('error')) {
          throw const FormatException(
            'Voice service could not process the answer.',
          );
        }
        // Handle n8n nested structures e.g. { "output": { ... } } or { "data": { ... } }
        if (data.containsKey('output') &&
            data['output'] is Map<String, dynamic>) {
          return data['output'] as Map<String, dynamic>;
        }
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          return data['data'] as Map<String, dynamic>;
        }
        return data;
      }

      return {};
    } finally {
      _requestInFlight = false;
    }
  }

  /// Applies returned extracted fields onto [PostJobFormState] without overwriting
  /// user fields if extracted values are empty/null.
  static bool applyExtractedData({
    required Map<String, dynamic> data,
    required PostJobFormState formState,
    required Function(String title, String desc, String location)
    onControllersUpdated,
  }) {
    if (data.isEmpty) return false;

    bool updated = false;

    // Title
    final title = data['title'] ?? data['job_title'] ?? data['jobTitle'];
    if (title != null && title.toString().trim().isNotEmpty) {
      formState.title = title.toString().trim();
      updated = true;
    }

    // Category
    final category =
        data['category'] ?? data['work_category'] ?? data['workType'];
    if (category != null && category.toString().trim().isNotEmpty) {
      final catStr = category.toString().trim();
      // Match against supported categories
      const validCategories = [
        'Harvesting',
        'Sowing',
        'Spraying',
        'Weeding',
        'Irrigation',
        'Pruning',
        'Tractor Driving',
        'General Work',
      ];
      final match = validCategories.firstWhere(
        (c) => c.toLowerCase() == catStr.toLowerCase(),
        orElse: () => '',
      );
      if (match.isNotEmpty) {
        formState.category = match;
        updated = true;
      }
    }

    // Description
    final desc =
        data['description'] ?? data['job_description'] ?? data['details'];
    if (desc != null && desc.toString().trim().isNotEmpty) {
      formState.description = desc.toString().trim();
      updated = true;
    }

    // Location
    final location =
        data['location'] ??
        data['farm_location'] ??
        data['address'] ??
        data['city'];
    if (location != null && location.toString().trim().isNotEmpty) {
      formState.location = location.toString().trim();
      updated = true;
    }

    // Coordinates if provided
    final lat = data['latitude'] ?? data['lat'];
    final lng = data['longitude'] ?? data['lng'] ?? data['lon'];
    if (lat != null && lng != null) {
      formState.latitude =
          double.tryParse(lat.toString()) ?? formState.latitude;
      formState.longitude =
          double.tryParse(lng.toString()) ?? formState.longitude;
    }

    // Workers Required
    final workers =
        data['workers_required'] ??
        data['workers'] ??
        data['worker_count'] ??
        data['number_of_workers'];
    if (workers != null) {
      final w = int.tryParse(workers.toString());
      if (w != null && w > 0) {
        formState.workersRequired = w;
        updated = true;
      }
    }

    // Salary / Wage
    final wage =
        data['salary'] ?? data['wage'] ?? data['daily_wage'] ?? data['pay'];
    if (wage != null) {
      final s =
          int.tryParse(wage.toString()) ??
          double.tryParse(wage.toString())?.toInt();
      if (s != null && s > 0) {
        formState.salary = s;
        updated = true;
      }
    }

    // Start & End dates
    final startDateStr =
        data['start_date'] ?? data['startDate'] ?? data['date'];
    if (startDateStr != null) {
      final parsed = DateTime.tryParse(startDateStr.toString());
      if (parsed != null) {
        formState.startDate = parsed;
        updated = true;
      }
    }

    final endDateStr = data['end_date'] ?? data['endDate'];
    if (endDateStr != null) {
      final parsed = DateTime.tryParse(endDateStr.toString());
      if (parsed != null) {
        formState.endDate = parsed;
        updated = true;
      }
    }

    // Notify caller to update text controllers
    onControllersUpdated(
      formState.title,
      formState.description,
      formState.location,
    );

    return updated;
  }
}
