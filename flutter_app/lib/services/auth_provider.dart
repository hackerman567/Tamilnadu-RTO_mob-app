import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/app_models.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  UserModel? _user;
  bool _isLoading = false;
  String? _token;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  AuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('access_token');
    if (_token != null) {
      await fetchProfile();
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      // For demo, we accept any credentials
      final response = await _apiService.login(email, password);
      _token = response.data['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', _token!);
      await fetchProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> register(String name, String email, String phone) async {
    _isLoading = true;
    notifyListeners();
    
    // Create new user model
    final newUser = UserModel(
      userId: DateTime.now().millisecondsSinceEpoch,
      name: name,
      email: email,
      phone: phone,
      address: "Select City",
      isVerified: false,
      registrationDate: DateTime.now(),
      profilePhotoUrl: "https://i.pravatar.cc/150?u=$email",
    );

    _user = newUser;
    _token = "demo_token_${newUser.userId}";
    
    // Update mock state in API service
    ApiService.updateMockUser(newUser);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', _token!);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    try {
      _user = await _apiService.getProfile();
      notifyListeners();
    } catch (e) {
      logout();
    }
  }

  Future<void> updateProfile({String? name, String? phone, String? address, String? photoUrl}) async {
    if (_user != null) {
      debugPrint("AuthProvider: Starting profile update...");
      // Append a timestamp to the photo URL if it's changing to bypass caching
      String? finalPhotoUrl = photoUrl;
      if (photoUrl != null) {
        finalPhotoUrl = photoUrl.contains('?') 
          ? "$photoUrl&t=${DateTime.now().millisecondsSinceEpoch}"
          : "$photoUrl?t=${DateTime.now().millisecondsSinceEpoch}";
      }

      _user = _user!.copyWith(
        name: name,
        phone: phone,
        address: address,
        profilePhotoUrl: finalPhotoUrl,
      );
      
      // PERSIST FIRST
      await ApiService.updateMockUser(_user!);
      debugPrint("AuthProvider: Profile persisted. Notifying listeners...");
      
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    notifyListeners();
  }
}
