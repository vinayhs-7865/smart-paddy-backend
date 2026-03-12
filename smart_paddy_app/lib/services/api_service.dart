import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  // Render backend URL
  static const String baseUrl =
      "https://smart-paddy-api.onrender.com";

  static Future<Map<String, dynamic>> predict(
      double lat,
      double lon,
      double landSize,
      String plantingDate) async {

    try {

      final Uri url = Uri.parse(
          "$baseUrl/predict?lat=$lat&lon=$lon&land_size=$landSize&planting_date=$plantingDate");

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "error": "Server error: ${response.statusCode}"
        };
      }

    } catch (e) {

      return {
        "error": "Failed to connect to server",
        "details": e.toString()
      };

    }
  }
}