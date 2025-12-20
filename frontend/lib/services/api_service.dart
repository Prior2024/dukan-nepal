import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000'; // Change to your IP for mobile

  final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));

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
    ));
  }

  Future<Response> register(Map<String, dynamic> data) {
    return _dio.post('/register', data: data);
  }

  Future<Response> login(String phone) {
    return _dio.post('/login', data: {'phone': phone});
  }

  Future<Response> getUsers() {
    return _dio.get('/users/');
  }

  Future<Response> getProfile() {
    return _dio.get('/me');
  }
}

final apiService = ApiService();