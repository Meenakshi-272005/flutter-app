import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final StorageService _storage = StorageService();

  Future<LoginResponse> login(String email, String password) async {
    try {
      final response = await _apiService.post(
        '/auth/login',
        data: LoginRequest(email: email, password: password).toJson(),
      );

      if (response.statusCode == 200) {
        final loginResponse = LoginResponse.fromJson(response.data);
        
        await _storage.saveToken(loginResponse.data.token);
        await _storage.saveUser(loginResponse.data.user);
        
        return loginResponse;
      } else {
        throw Exception('Login failed');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<LoginResponse> register(String name, String email, String password) async {
    try {
      final response = await _apiService.post(
        '/auth/register',
        data: RegisterRequest(name: name, email: email, password: password).toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final registerResponse = LoginResponse.fromJson(response.data);
        
        await _storage.saveToken(registerResponse.data.token);
        await _storage.saveUser(registerResponse.data.user);
        
        return registerResponse;
      } else {
        throw Exception('Registration failed');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> logout() async {
    await _storage.clearAll();
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getToken();
    return token != null;
  }

  Future<User?> getCurrentUser() async {
    return await _storage.getUser();
  }
}