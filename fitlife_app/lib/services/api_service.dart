import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.11.103:8000/api';
  //static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<Map<String, dynamic>?> registerUser({
    required String name,
    required String email,
    required String password,
    required int age,
    required String sex,
    required int height,
    required int weight,
    required String goal,
    required int dailyCalories,
    required int dailyProtein,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'age': age,
          'sex': sex,
          'height': height,
          'weight': weight,
          'goal': goal,
          'dailyCalories': dailyCalories,
          'dailyProtein': dailyProtein,
        }),
      ).timeout(const Duration(seconds: 8));

      print('REGISTER STATUS: ${response.statusCode}');
      print('REGISTER BODY: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      print('REGISTER ERROR: $e');
      return null;
    }
  }

  static Future<String> sendChatbotMessage({
    required int userId,
    required String message,
  }) async {
    if (userId <= 0) {
      return 'Please login first so I can use your FitLife profile.';
    }

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chatbot/message'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['reply'] ?? 'I could not understand that.';
      }

      return 'FitLife AI is online, but it could not answer right now. Please try again.';
    } catch (e) {
      print('CHATBOT ERROR: $e');
      return 'FitLife AI is offline right now. You can still use the app, and I will be back when the backend and Ollama are running.';
    }
  }

  static Future<void> warmupChatbot() async {
    try {
      await http
          .get(
            Uri.parse('$baseUrl/chatbot/warmup'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // Silent fail. Chatbot still works if Ollama wakes later.
    }
  }

  static Future<Map<String, dynamic>?> getNutritionSummary({
    required int userId,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/nutrition/summary/$userId'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      print('SUMMARY ERROR: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<List<dynamic>> getNutritionLogs({
    required int userId,
    String filter = 'today',
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/nutrition/user/$userId/filter/$filter'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      print('GET LOGS ERROR: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>?> addNutritionLog({
    required int userId,
    required String foodName,
    required int calories,
    required int protein,
    required int carbs,
    required int fat,
    required int quantity,
  }) async {
    if (userId <= 0) return null;

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/nutrition/add'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'foodName': foodName,
              'calories': calories,
              'protein': protein,
              'carbs': carbs,
              'fat': fat,
              'quantity': quantity,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      print('ADD NUTRITION STATUS: ${response.statusCode}');
      print('ADD NUTRITION BODY: ${response.body}');
      return null;
    } catch (e) {
      print('ADD NUTRITION ERROR: $e');
      return null;
    }
  }
  
  static Future<String?> createCheckoutSession(int userId) async {
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/create-checkout/$userId'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['url'];
      }

      print('CHECKOUT STATUS: ${response.statusCode}');
      print('CHECKOUT BODY: ${response.body}');
      return null;
    } catch (e) {
      print('CHECKOUT ERROR: $e');
      return null;
    }
  }

  static Future<bool> checkPremiumStatus(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/payment/status/$userId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['isPremium'] == true;
      }

      return false;
    } catch (e) {
      print('CHECK PREMIUM ERROR: $e');
      return false;
    }
  }
}
