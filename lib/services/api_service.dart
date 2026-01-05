import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'http://mkah.atwebpages.com';

  Future<Map<String, dynamic>> registerUser(
    String firstName,
    String lastName,
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/register.php');
    final body = jsonEncode({
      "first_name": firstName,
      "last_name": lastName,
      "email": email,
      "password": password,
    });
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      // Debug
      print("Register POST URL: $url");
      print("Register POST Body: $body");
      print("Response: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }

  Future<Map<String, dynamic>> loginUser(String email, String password) async {
    final url = Uri.parse('$baseUrl/login.php');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        var decodedResponse = jsonDecode(response.body);

        if (decodedResponse['success'] && decodedResponse['user'] != null) {
          var userId = decodedResponse['user']['id'];
          if (userId is String) {
            decodedResponse['user']['id'] = int.tryParse(userId) ?? 0;
          }
        }

        return decodedResponse;
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }

  Future<Map<String, dynamic>> addSubscription(
    int userId,
    String subscriptionType,
  ) async {
    final url = Uri.parse('$baseUrl/add_subscription.php');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "subscription_type": subscriptionType,
        }),
      );

      if (response.statusCode == 200) {
        var decodedResponse = jsonDecode(response.body);
        return decodedResponse;
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }

  Future<List<dynamic>> fetchTrainingPlans() async {
    final url = Uri.parse('$baseUrl/get_training-plans.php');
    try {
      final response = await http.get(url);
      print("API Response Status Code: ${response.statusCode}");
      print("API Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data['training_plans'];
        } else {
          print("Error from API: ${data['message']}");
          return [];
        }
      } else {
        print("API error: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }

  Future<List<dynamic>> fetchDietPlans() async {
    final url = Uri.parse('$baseUrl/get_diet_plans.php');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data['diet_plans'];
        } else {
          return [];
        }
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchActiveSubscription(int userId) async {
    final url = Uri.parse('$baseUrl/get_active_subscription.php');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId}),
      );

      if (response.statusCode == 200) {
        var decodedResponse = jsonDecode(response.body);
        return decodedResponse;
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }

  Future<Map<String, dynamic>> getPersonalInfo(int userId) async {
    final url = Uri.parse('$baseUrl/get_personal_info.php');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_id": userId}),
      );

      if (response.statusCode == 200) {
        var decodedResponse = jsonDecode(response.body);
        return decodedResponse;
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }

  Future<Map<String, dynamic>> savePersonalInfo(
    int userId,
    String gender,
    double height,
    double weight,
    String birthday,
  ) async {
    final url = Uri.parse('$baseUrl/save_personal_info.php');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "gender": gender,
          "height": height,
          "weight": weight,
          "birthday": birthday,
        }),
      );

      if (response.statusCode == 200) {
        var decodedResponse = jsonDecode(response.body);
        return decodedResponse;
      } else {
        return {
          "success": false,
          "message": "Server error: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {"success": false, "message": "An error occurred: $e"};
    }
  }
}
