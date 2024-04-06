import 'package:http/http.dart' as http;
import 'package:telefoncum/constants/config.dart';

class AuthService {
  Future<http.Response> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ConfigConstant.baseUrl}/oauth/login'),
      body: {'username': username, 'password': password},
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
