import 'package:fitness_app/daywiseexercise.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Model for an exercise category/item with safe parsing
class ExerciseCategory {
  final String id;
  final String name;
  final String image;
  final String description;

  ExerciseCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
  });

  factory ExerciseCategory.fromJson(Map<String, dynamic> json) {
    return ExerciseCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

/// Model for a banner item with safe parsing
class BannerItem {
  final String id;
  final String imageUrl;
  final String title;
  final String description;

  BannerItem({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.description,
  });

  factory BannerItem.fromJson(Map<String, dynamic> json) {
    return BannerItem(
      id: json['id']?.toString() ?? '',
      imageUrl: json['image']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }
}

class ApisPage extends StatefulWidget {
  const ApisPage({super.key});

  /// Fetch images for use across the app (e.g. carousel)
  /// Returns the decoded JSON list from Picsum API.
  static Future<List<dynamic>> fetchImages() async {
    final url = Uri.parse(
      'https://yowasfitness.verticalinfotech.in/fitness_api/public/api/banners',
    );
    final response = await http
        .get(url)
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Request timeout'),
        );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      debugPrint('Banners API response: $data');
      List bannersList = [];
      if (data is Map<String, dynamic>) {
        // Try common keys
        bannersList = data['banners'] ?? data['data'] ?? data['results'] ?? [];
      } else if (data is List) {
        bannersList = data;
      }
      return bannersList
          .whereType<Map<String, dynamic>>()
          .map((e) => BannerItem.fromJson(e))
          .toList();
    }
    throw Exception('Failed to fetch images: ${response.statusCode}');
  }

  /// Fetch categories/products for use across the app.
  /// Uses FakeStore API and returns the decoded JSON list.
  static Future<List<dynamic>> fetchCategories() async {
    final url = Uri.parse(
      'http://yowasfitness.verticalinfotech.in/fitness_api/public/api/excercises',
    );
    // Try to get auth token from SharedPreferences if available
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('authToken');

    Map<String, String> headers = {'Content-Type': 'application/json'};
    if (savedToken != null && savedToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $savedToken';
    }

    final response = await http
        .get(url, headers: headers)
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Request timeout'),
        );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List categoriesList = [];
      if (data is Map<String, dynamic>) {
        categoriesList =
            data['excercises'] ?? data['categories'] ?? data['data'] ?? [];
      } else if (data is List) {
        categoriesList = data;
      }
      return categoriesList
          .whereType<Map<String, dynamic>>()
          .map((e) => ExerciseCategory.fromJson(e))
          .toList();
    }
    throw Exception('Failed to fetch categories: ${response.statusCode}');
  }

  /// Validate user login using verticalinfotech API
  /// Returns token if successful
  static Future<String> validateLogin({
    required String loginid,
    required String password,
  }) async {
    final url = Uri.parse(
      'http://yowasfitness.verticalinfotech.in/fitness_api/public/api/login',
    );

    debugPrint('Login URL: $url');

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'loginid': loginid, 'password': password}),
        )
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Request timeout'),
        );

    debugPrint('Login Response Status: ${response.statusCode}');
    debugPrint('Login Response Body: ${response.body}');

    try {
      // Check if response is JSON
      if (!response.headers['content-type']!.toLowerCase().contains(
        'application/json',
      )) {
        throw Exception('Server did not return JSON.');
      }
      final data = json.decode(response.body) as Map<String, dynamic>;
      debugPrint('Login Response Data: $data');

      // Check if status is success
      final status = data['status'];
      if (status == 'success') {
        // Extract auth_token from response
        final token = data['auth_token'] as String?;

        if (token != null && token.isNotEmpty) {
          debugPrint('Auth token extracted: $token');
          return token;
        }

        throw Exception('No auth_token received from server');
      }

      // Handle failure responses
      final message = data['message'] ?? 'Login failed';
      throw Exception(message);
    } catch (e) {
      debugPrint('Login error details: $e');
      rethrow;
    }
  }

  /// Fetch user profile using auth token
  /// Returns user data if successful
  static Future<Map<String, dynamic>> getUserProfile(String authToken) async {
    final url = Uri.parse(
      'http://yowasfitness.verticalinfotech.in/api/public/index.php/api/customerprofile',
    );
    final response = await http
        .get(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $authToken',
          },
        )
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Request timeout'),
        );

    debugPrint('Profile Response Status: ${response.statusCode}');
    debugPrint('Profile Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      debugPrint('User Profile Data: $data');
      return data;
    }

    throw Exception('Failed to fetch profile: ${response.statusCode}');
  }

  static Future<List<Routine>> fetchRoutines() async {
    const String baseUrl =
        'http://yowasfitness.verticalinfotech.in/fitness_api/public/api/myexcercises';

    // Try to get auth token from SharedPreferences if available
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('authToken');

    Map<String, String> headers = {'Content-Type': 'application/json'};
    if (savedToken != null && savedToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $savedToken';
    }

    debugPrint(
      'Fetching routines from $baseUrl (with auth: ${savedToken != null})',
    );

    // Helper to check if response is HTML (error page)
    bool _isHtml(String body) {
      return body.trimLeft().toLowerCase().startsWith('<!doctype html') ||
          body.trimLeft().toLowerCase().startsWith('<html');
    }

    // First try GET with optional auth header
    var response = await http
        .get(Uri.parse(baseUrl), headers: headers)
        .timeout(
          const Duration(seconds: 10),
          onTimeout: () => throw Exception('Request timeout'),
        );

    debugPrint('Routines Response Status: ${response.statusCode}');
    debugPrint('Routines Response Body: ${response.body}');

    // If server rejects GET (non-200), try POST with auth in body as fallback
    if (response.statusCode != 200 || _isHtml(response.body)) {
      try {
        final body = savedToken != null
            ? json.encode({'auth_token': savedToken})
            : null;
        debugPrint('Retrying routines with POST and body: $body');
        response = await http
            .post(Uri.parse(baseUrl), headers: headers, body: body)
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () => throw Exception('Request timeout'),
            );

        debugPrint('Routines POST Status: ${response.statusCode}');
        debugPrint('Routines POST Body: ${response.body}');
      } catch (e) {
        throw Exception('Failed to load exercises (POST retry error): $e');
      }
    }

    // If still not valid JSON, show a clear error
    if (response.statusCode != 200 || _isHtml(response.body)) {
      throw Exception(
        'Failed to load exercises: API returned HTML or error page.\nStatus: ${response.statusCode}\nBody: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}',
      );
    }

    Map<String, dynamic> data;
    try {
      data = json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw Exception(
        'Failed to parse API response as JSON.\nBody: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}',
      );
    }

    // Accept multiple possible status fields/values
    final statusVal = data['newstatus'] ?? data['status'] ?? data['success'];
    final statusStr = statusVal?.toString().toLowerCase() ?? '';
    if (!(statusStr == 'true' || statusStr == 'success' || statusStr == '1')) {
      // No routines available or API reported failure — return empty list
      debugPrint('Routines API reported non-success status: $statusVal');
      return [];
    }

    final List routinesJson = data['routines'] ?? [];
    return routinesJson
        .map((e) => Routine.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  State<ApisPage> createState() => _ApisPageState();
}

class _ApisPageState extends State<ApisPage> {
  final List<Map<String, String>> _apis = [];

  void _addApi() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) {
        final nameCtl = TextEditingController();
        final urlCtl = TextEditingController();
        return AlertDialog(
          title: const Text('Add API'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: urlCtl,
                decoration: const InputDecoration(labelText: 'Endpoint'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameCtl.text.trim();
                final url = urlCtl.text.trim();
                if (name.isNotEmpty && url.isNotEmpty) {
                  Navigator.pop(context, {'name': name, 'url': url});
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      setState(() => _apis.add(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('APIs')),
      body: _apis.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No APIs added yet',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addApi,
                    icon: const Icon(Icons.add),
                    label: const Text('Add API'),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _apis.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final api = _apis[index];
                return Card(
                  child: ListTile(
                    title: Text(api['name'] ?? ''),
                    subtitle: Text(api['url'] ?? ''),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => _apis.removeAt(index)),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addApi,
        tooltip: 'Add API',
        child: const Icon(Icons.add),
      ),
    );
  }
}
