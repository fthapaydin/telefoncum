import 'package:http/http.dart' as http;
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/helper/lib/helper/shared_preferences_helper.dart';

class ProductService {
  Future<http.Response> fetchProduct({required int page, bool? isSelled}) async {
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
}
