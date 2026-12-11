/* import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PaymobService {
  static const String paymobApiKey =
      'ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TWpFME1qWTJMQ0p1WVcxbElqb2lNVGMxTXpFd016RTFNeTR3TVRFeE5EUWlmUS5Pa0xSdUJiX1VLN1dHYlg3MkVTeUFXUDFnUVplbTdzSFlfZGZxRW9fa0RJQTQ5aUpGV2dXM1RzME5SSjIwek1WOXJLNVVIZHAtX0JaS2N6TU1UN0s1UQ==';
  static const String walletIntegrationId = '5199123';
  static const String integrationId = '2269200';
  static const String iframeId = '405919';

  static Future<void> startPayment(int amountCents, String phone) async {
    final token = await getAuthToken();
    //final orderId = await createOrder(token, amountCents);
    //   final paymentKey = await _getPaymen \
    //tKey(token, orderId, amountCents, phone); 
    /// await _openPaymentPage(paymentKey);
  }

  static Future<String> getAuthToken() async {
    final response = await http.post(Uri.parse('https://accept.paymob.com/api/auth/tokens'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'api_key': paymobApiKey}));
    return jsonDecode(response.body)['token'];
  }

  static Future<int> createOrder(String token, int amountCents, List<dynamic> items) async {
    if (token.isEmpty) {
      throw Exception('Auth token is empty');
    }
    if (amountCents <= 0) {
      throw Exception('Amount must be greater than zero');
    }
    if (items.isEmpty) {
      throw Exception('Items list cannot be empty');
    }
    Constarcts.myLoggingF('Creating order with token: $token');
    Constarcts.myLoggingF('Creating order with amount: $amountCents');
    Constarcts.myLoggingF('Creating order with items: ${(items)}');
    Constarcts.myLoggingF('Creating order with integrationId: $integrationId');
    Constarcts.myLoggingF('Creating order with walletIntegrationId: $walletIntegrationId');
    Constarcts.myLoggingF('Creating order with iframeId: $iframeId');
    final response = await http.post(
      Uri.parse('https://accept.paymob.com/api/ecommerce/orders'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'auth_token': token, 'delivery_needed': false, 'amount_cents': '$amountCents', 'currency': 'EGP', 'items': items}),
    );
    Constarcts.myLoggingINS(jsonDecode(response.body));
    return jsonDecode(response.body)['id'];
  }
  cersol.   qcode
  

  static Future<String> getPaymentKey({required String token, required int orderId, required int amountCents, required Map userdatas, required String integrationIdWW}) async {
    final response = await http.post(
      Uri.parse('https://accept.paymob.com/api/acceptance/payment_keys'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'auth_token': token,
        'amount_cents': '$amountCents',
        'expiration': 3600,
        'order_id': orderId,
        'billing_data': {
          'first_name': userdatas['name'] ?? 'Test',
          'last_name': 'user',
          'phone_number': userdatas['phone'] ?? 'Test',
          'email': 'email@example.com',
          'apartment': 'NA',
          'floor': 'NA',
          'street': 'NA',
          'building': 'NA',
          'shipping_method': 'NA',
          'postal_code': 'NA',
          'city': 'NA',
          'country': 'EG',
          'state': 'NA',
        },
        'currency': 'EGP',
        'integration_id': integrationIdWW,
      }),
    );
    Constarcts.myLoggingINS(jsonDecode(response.body));
    return jsonDecode(response.body)['token'];
  }

  static Future<void> _openPaymentPage(String paymentKey) async {
    final url = 'https://accept.paymob.com/api/acceptance/iframes/$iframeId?payment_token=$paymentKey';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not open payment page';
    }
  }
}
 */
