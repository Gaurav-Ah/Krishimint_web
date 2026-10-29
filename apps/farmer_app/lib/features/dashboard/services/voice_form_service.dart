import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/post_job_form_state.dart';

class VoiceFormService {
  static const String webhookUrl =
      'https://gauravahire1.app.n8n.cloud/webhook-test/34fdcab7-1b93-4859-9475-1e033711ca1f';

  final Dio _dio;

  VoiceFormService({Dio? dio})
      : _dio = dio ??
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
  Future<Map<String, dynamic>> parseVoiceInput(String transcript) async {
    try {
      final payload = {
        'transcript': transcript,
        'text': transcript,
        'message': transcript,
        'source': 'farmer_app_voice',
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint('Calling n8n voice webhook: $webhookUrl with payload: $payload');

      final response = await _dio.post(
        webhookUrl,
        data: payload,
      );

      debugPrint('n8n response status: ${response.statusCode}');
      debugPrint('n8n response data: ${response.data}');

      if (response.data == null) {
        return {};
      }

      dynamic data = response.data;
      if (data is String) {
        try {
          data = jsonDecode(data);
        } catch (_) {
          return {'raw': data};
        }
      }

      if (data is List && data.isNotEmpty) {
        data = data.first;
      }

      if (data is Map<String, dynamic>) {
        // Handle n8n nested structures e.g. { "output": { ... } } or { "data": { ... } }
        if (data.containsKey('output') && data['output'] is Map<String, dynamic>) {
          return data['output'] as Map<String, dynamic>;
        }
        if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
          return data['data'] as Map<String, dynamic>;
        }
        return data;
      }

      return {};
    } on DioException catch (e) {
      debugPrint('DioException in n8n voice webhook: ${e.message}');
      rethrow;
    } catch (e) {
      debugPrint('Error in VoiceFormService: $e');
      rethrow;
    }
  }

  /// Applies returned extracted fields onto [PostJobFormState] without overwriting
  /// user fields if extracted values are empty/null.
  static bool applyExtractedData({
    required Map<String, dynamic> data,
    required PostJobFormState formState,
    required Function(String title, String desc, String location) onControllersUpdated,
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
    final category = data['category'] ?? data['work_category'] ?? data['workType'];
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
    final desc = data['description'] ?? data['job_description'] ?? data['details'];
    if (desc != null && desc.toString().trim().isNotEmpty) {
      formState.description = desc.toString().trim();
      updated = true;
    }

    // Location
    final location = data['location'] ?? data['farm_location'] ?? data['address'] ?? data['city'];
    if (location != null && location.toString().trim().isNotEmpty) {
      formState.location = location.toString().trim();
      updated = true;
    }

    // Coordinates if provided
    final lat = data['latitude'] ?? data['lat'];
    final lng = data['longitude'] ?? data['lng'] ?? data['lon'];
    if (lat != null && lng != null) {
      formState.latitude = double.tryParse(lat.toString()) ?? formState.latitude;
      formState.longitude = double.tryParse(lng.toString()) ?? formState.longitude;
    }

    // Workers Required
    final workers = data['workers_required'] ?? data['workers'] ?? data['worker_count'] ?? data['number_of_workers'];
    if (workers != null) {
      final w = int.tryParse(workers.toString());
      if (w != null && w > 0) {
        formState.workersRequired = w;
        updated = true;
      }
    }

    // Salary / Wage
    final wage = data['salary'] ?? data['wage'] ?? data['daily_wage'] ?? data['pay'];
    if (wage != null) {
      final s = int.tryParse(wage.toString()) ?? double.tryParse(wage.toString())?.toInt();
      if (s != null && s > 0) {
        formState.salary = s;
        updated = true;
      }
    }

    // Start & End dates
    final startDateStr = data['start_date'] ?? data['startDate'] ?? data['date'];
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
    onControllersUpdated(formState.title, formState.description, formState.location);

    return updated;
  }
}
