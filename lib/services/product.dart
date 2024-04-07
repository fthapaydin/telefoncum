import 'package:http/http.dart' as http;
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/helper/lib/helper/shared_preferences_helper.dart';

class ProductService {
  Future<http.Response> fetchProduct({
    required int page,
    bool? isSelled,
  }) async {
    final Map<String, dynamic> queryParams = {'page': page.toString()};

    if (isSelled != null && isSelled) {
      queryParams['is_selled'] = 1.toString();
    }

    final Uri uri = Uri.parse('${ConfigConstant.baseUrl}/product').replace(
      queryParameters: queryParams,
    );
    String token = await SharedPreferencesHelper.getString("token") ?? "";

    final response = await http.get(uri, headers: {
      'Authorization': "Bearer ${token}",
      'Accept': 'application/json',
      'Content-type': 'application/json',
    });
    return response;
  }

  Future<http.Response> fetchDevices({required int brandId}) async {
    final Map<String, dynamic> queryParams = {'brand_id': brandId.toString()};

    String token = await SharedPreferencesHelper.getString("token") ?? "";

    final Uri uri =
        Uri.parse('${ConfigConstant.baseUrl}/config/device').replace(
      queryParameters: queryParams,
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
    );
    return response;
  }

  Future<http.Response> fetchBrands() async {
    String token = await SharedPreferencesHelper.getString("token") ?? "";
    final Uri uri = Uri.parse('${ConfigConstant.baseUrl}/config/brands');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
    );
    return response;
  }

  Future<http.Response> createProduct(String jsonData) async {
    String token = await SharedPreferencesHelper.getString("token") ?? "";

    final url = Uri.parse('${ConfigConstant.baseUrl}/product');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
      body: jsonData,
    );
    return response;
  }

  Future<http.Response> deleteProduct({
    required String jsonData,
  }) async {
    String token = await SharedPreferencesHelper.getString("token") ?? "";

    final response = await http.delete(
      Uri.parse('${ConfigConstant.baseUrl}/product'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
      body: jsonData,
    );
    return response;
  }

  Future<http.Response> updateProduct({
    required String jsonData,
  }) async {
    String token = await SharedPreferencesHelper.getString("token") ?? "";

    final response = await http.put(
      Uri.parse('${ConfigConstant.baseUrl}/product'),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-type': 'application/json',
      },
      body: jsonData,
    );
    return response;
  }
}
