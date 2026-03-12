import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {

  static const baseUrl =
      "https://distractive-mammillate-arturo.ngrok-free.dev";

  static Future<Map<String, dynamic>> predict(
      double lat,
      double lon,
      double landSize,
      String plantingDate) async {

    final url = Uri.parse(
        "$baseUrl/predict?lat=$lat&lon=$lon&land_size=$landSize&planting_date=$plantingDate");

    final response = await http.get(url);

    return jsonDecode(response.body);
  }
}