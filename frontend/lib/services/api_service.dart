import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000'; // Using IP to avoid localhost resolution issues

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    // Dio defaults to application/json — perfect for our BaseModel backend
  ));

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) {
        debugPrint('Dio error: ${e.response?.statusCode} - ${e.response?.data}');
        handler.next(e);
      },
    ));
  }

  Future<Response> sendOtp(String phone, {String? email}) async {
    return await _dio.post('/auth/send-otp', data: {
      'phone': phone,
      if (email != null && email.isNotEmpty) 'email': email,
    });
  }

  Future<Response> verifyOtp(String phone, String otp) async {
    return await _dio.post('/auth/verify-otp', data: {
      'phone': phone,
      'otp': otp,
    });
  }

  // Products
  Future<List<dynamic>> fetchProducts({int? merchantId, String? search}) async {
    final response = await _dio.get('/products/', queryParameters: {
      if (merchantId != null) 'merchant_id': merchantId,
      if (search != null) 'search': search,
    });
    return response.data;
  }

  Future<Response> addProduct(Map<String, dynamic> productData) async {
    return await _dio.post('/products/', data: productData);
  }

  Future<Response> updateProduct(int productId, Map<String, dynamic> productData) async {
    return await _dio.put('/products/$productId', data: productData);
  }

  Future<Response> deleteProduct(int productId) async {
    return await _dio.delete('/products/$productId');
  }

  Future<List<dynamic>> fetchMerchants() async {
    final response = await _dio.get('/users/merchants');
    return response.data;
  }

  Future<Response> updateProfile(Map<String, dynamic> data) async {
    return await _dio.put('/users/me', data: data);
  }

  // Orders
  Future<Response> createOrder(Map<String, dynamic> orderData) async {
    return await _dio.post('/orders/', data: orderData);
  }

  Future<List<dynamic>> fetchOrders({String role = 'customer'}) async {
    final response = await _dio.get('/orders/', queryParameters: {'role': role});
    return response.data;
  }

  Future<Response> updateOrderStatus(int orderId, String status) async {
    return await _dio.put('/orders/$orderId/status', queryParameters: {'status': status});
  }

  // Polling / Notifications
  Future<List<dynamic>> pollNewOrders() async {
    final response = await _dio.get('/orders/', queryParameters: {'role': 'merchant', 'status': 'pending'});
    return response.data;
  }

  Future<dynamic> pollOrderStatus(int orderId) async {
     final response = await _dio.get('/orders/'); // Simplified, usually you'd get specific one
     final orders = response.data as List;
     return orders.firstWhere((o) => o['id'] == orderId, orElse: () => null);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> saveUserInfo(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', user['id']);
    await prefs.setString('user_name', user['name'] ?? 'User');
    await prefs.setBool('is_merchant', user['is_merchant'] ?? false);
  }

  Future<void> setSessionRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_role', role);
  }

  Future<String?> getSessionRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('session_role');
  }

  Future<Map<String, dynamic>> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getInt('user_id'),
      'name': prefs.getString('user_name'),
      'is_merchant': prefs.getBool('is_merchant') ?? false,
      'session_role': prefs.getString('session_role'),
    };
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('is_merchant');
    await prefs.remove('session_role');
  }
}

final apiService = ApiService();