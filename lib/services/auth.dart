import 'package:http/http.dart' as http;
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/helper/lib/helper/shared_preferences_helper.dart';

class AuthService {
  Future<http.Response> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ConfigConstant.baseUrl}/oauth/login'),
      body: {'username': username, 'password': password},
    );
    return response;
  }

  Future<http.Response> getStats() async {
    
    String token = await SharedPreferencesHelper.getString("token") ?? "";
    final response = await http.get(
      Uri.parse('${ConfigConstant.baseUrl}/product/stats'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
    );

    return response;
  }

  Future<http.Response> register(
    String email,
    String name,
    String surname,
    String password,
    String username,
    String telephone,
  ) async {
    final response = await http.post(
      Uri.parse('${ConfigConstant.baseUrl}/oauth/register'),
      body: {
        'email': email,
        'name': name,
        'surname': surname,
        'password': password,
        'username': username,
        'telephone': telephone
      },
    );

    return response;
  }
}
