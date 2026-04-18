import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/supplier.dart';
import '../models/criterion.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/SPK-Pemilihan-supplier/api';
    }
    
    // Check if we're running on Desktop (Linux, Windows, macOS)
    if (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:8080/SPK-Pemilihan-supplier/api';
    }

    // Default to Android Emulator IP for Mobile
    return 'http://localhost:8080/SPK-Pemilihan-supplier/api';
  }

  static Future<List<Supplier>> getSuppliers() async {
    final response = await http.get(Uri.parse('$baseUrl/suppliers.php'));
    if (response.statusCode == 200) {
      Iterable l = json.decode(response.body);
      return List<Supplier>.from(l.map((model) => Supplier.fromJson(model)));
    } else {
      throw Exception('Failed to load suppliers');
    }
  }

  static Future<void> addSupplier(Supplier supplier) async {
    await http.post(
      Uri.parse('$baseUrl/suppliers.php'),
      body: json.encode(supplier.toJson()),
    );
  }

  static Future<void> deleteSupplier(int id) async {
    await http.delete(Uri.parse('$baseUrl/suppliers.php?id=$id'));
  }

  static Future<List<Criterion>> getCriteria() async {
    final response = await http.get(Uri.parse('$baseUrl/criteria.php'));
    if (response.statusCode == 200) {
      Iterable l = json.decode(response.body);
      return List<Criterion>.from(l.map((model) => Criterion.fromJson(model)));
    } else {
      throw Exception('Failed to load criteria');
    }
  }

  static Future<void> saveEvaluation(String title, List<Map<String, dynamic>> results) async {
    await http.post(
      Uri.parse('$baseUrl/history.php'),
      body: json.encode({
        'title': title,
        'results': results,
      }),
    );
  }

  static Future<List<dynamic>> getHistory() async {
    final response = await http.get(Uri.parse('$baseUrl/history.php'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load history');
    }
  }

  static Future<List<dynamic>> getSessionDetails(int sessionId) async {
    final response = await http.get(Uri.parse('$baseUrl/history.php?session_id=$sessionId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load session details');
    }
  }

  static Future<bool> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      body: json.encode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userName', data['data']['name']);
      return true;
    }
    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }
}
