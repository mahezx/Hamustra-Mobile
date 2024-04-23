import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hamustra_mobile/method/api.dart';
import 'dart:convert';

enum TokenValidity { loading, valid, invalid }

class AuthController {
  final tokenValidity = TokenValidity.loading.obs;

  Future<void> checkTokenValidity() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final token = sharedPreferences.getString('token');
    print(token);

    try {
      final response = await http.get(
        Uri.parse(apiUrl + '/auth-token-api'),
        headers: {'Authorization': 'Bearer $token'},
      );

      print(response.body);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData.containsKey('valid') && responseData['valid'] == true) {
          tokenValidity.value = TokenValidity.valid;
        } else {
          tokenValidity.value = TokenValidity.invalid;
        }
      } else {
        tokenValidity.value = TokenValidity.invalid;
      }
    } catch (e) {
      print('Error: $e');
      tokenValidity.value = TokenValidity.invalid;
    }
  }
}
