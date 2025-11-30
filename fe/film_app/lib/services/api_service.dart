import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000/api/films/"; 
  static Future<List<dynamic>> getFilms() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Gagal mengambil data");
    }
  }

  static Future<bool> addFilm(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );
    return response.statusCode == 201;
  }

  static Future<bool> updateFilm(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("$baseUrl$id/"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );
    return response.statusCode == 200;
  }

  static Future<bool> deleteFilm(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl$id/"));
    return response.statusCode == 204;
  }
}
