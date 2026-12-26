import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/client.dart';
import '../models/order.dart';
/*
class FratheliApiService {
  static const String _base =
      //'https://smapps.16mb.com/fratheli/site';
  'https://frathelicafe.com.br/api';

  final http.Client _client;

  FratheliApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Lista de pedidos
  Future<List<Order>> fetchOrders() async {
    final uri = Uri.parse('$_base/orders_api.php'); // 👈 mudou
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erro HTTP ${response.statusCode} ao buscar pedidos');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Formato inesperado de orders_api.php (esperado array)');
    }

    return decoded.map<Order>((e) => Order.fromJson(e)).toList();
  }

  /// Atualiza status do pagamento (agora congela custo quando virar PAGO)
  Future<Order> updatePaymentStatus({
    required String orderId,
    required String paymentStatus,
    String paymentProvider = 'PIX_MANUAL',
    String? paymentId,

    // ✅ NOVO: lista de custos congelados por item
    List<Map<String, dynamic>>? itemsCostAtSale,
  }) async {
    final uri = Uri.parse('$_base/api.php?action=update-payment');

    final payload = <String, dynamic>{
      'orderId': orderId,
      'paymentStatus': paymentStatus,
      'paymentProvider': paymentProvider,
      'paymentId': paymentId,
      // só manda se existir
      if (itemsCostAtSale != null) 'itemsCostAtSale': itemsCostAtSale,
    };

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode} ao atualizar pagamento');
    }

    final data = jsonDecode(res.body);

    if (data['success'] != true) {
      throw Exception('Falha na API: ${data['error'] ?? 'erro desconhecido'}');
    }

    return Order.fromJson(data['order']);
  }


  ///Atualiza status do envio
  Future<Order> updateShippingStatus({
    required String orderId,
    required String shippingStatus,
  }) async {
    // pode usar o mesmo api.php com outra action
    final uri = Uri.parse('$_base/api.php?action=update-shipping');

    final body = jsonEncode({
      'orderId': orderId,
      'shippingStatus': shippingStatus,
    });

    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (res.statusCode != 200) {
      throw Exception(
        'Erro HTTP ${res.statusCode} ao atualizar status de envio',
      );
    }

    final data = jsonDecode(res.body);

    if (data['success'] != true) {
      throw Exception('Falha na API: ${data['error'] ?? 'erro desconhecido'}');
    }

    // API deve devolver `order` atualizado
    return Order.fromJson(data['order']);
  }

  ///Delete ordens/pedidos(nao apaga clientes)
  Future<void> deleteOrder(String orderId) async {
    final uri = Uri.parse('https://frathelicafe.com.br/api/delete_order.php');

    final resp = await http.post(uri, body: {
      'orderId': orderId,
    });

    if (resp.statusCode != 200) {
      throw Exception(
        'Falha ao excluir pedido (HTTP ${resp.statusCode}): ${resp.body}',
      );
    }

    final data = jsonDecode(resp.body);

    if (data is! Map || data['success'] != true) {
      throw Exception('Erro ao excluir pedido: ${resp.body}');
    }
  }

  /// Lista de clientes
  Future<List<Client>> fetchClients() async {
    final uri = Uri.parse('$_base/clients_api.php'); // 👈 mudou
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erro HTTP ${response.statusCode} ao buscar clientes');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Formato inesperado de clients_api.php (esperado array)');
    }

    return decoded.map<Client>((e) => Client.fromJson(e)).toList();
  }

  /// (Opcional) detalhe do pedido, usando o api.php que você já tem
  Future<Map<String, dynamic>> fetchOrderDetail(String orderId) async {
    final uri = Uri.parse(
      '$_base/api.php?action=get-order&id=${Uri.encodeComponent(orderId)}',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
          'Erro HTTP ${response.statusCode} ao buscar detalhes do pedido');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map || decoded['order'] == null) {
      throw Exception('Formato inesperado em get-order');
    }

    final order = Order.fromJson(decoded['order']);
    Client? client;
    if (decoded['client'] != null) {
      client = Client.fromJson(decoded['client']);
    }

    return {
      'order': order,
      'client': client,
    };
  }


  Future<Order> updatePaymentStatusWithFrozenCosts({
    required String orderId,
    required String paymentStatus, // aqui vai 'PAGO'
    required List<Map<String, dynamic>> items, // itens já com custo congelado
  }) async {
    final url = Uri.parse('$_base/orders/$orderId/markPaid');

    final resp = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'paymentStatus': paymentStatus,
        'items': items,
      }),
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    return Order.fromJson(data);
  }


}
*/

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/client.dart';
import '../models/order.dart';

class FratheliApiService {
  static const String _base = 'https://frathelicafe.com.br/api';
  static const String _ordersBase = '$_base/orders';

  final http.Client _client;



  FratheliApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null || token.trim().isEmpty) {
      debugPrint('[FratheliApiService] auth_token não encontrado.');
      return null;
    }

    debugPrint('[FratheliApiService] token encontrado.');
    return token;
  }

  Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (withAuth) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  dynamic _decodeBody(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Resposta inválida do servidor (${response.statusCode}): ${response.body}',
      );
    }
  }

  Never _throwHttpError(String action, http.Response response) {
    throw Exception(
      'Erro HTTP ${response.statusCode} ao $action: ${response.body}',
    );
  }

  List<T> _mapList<T>(
      List list,
      T Function(Map<String, dynamic>) fromJson,
      ) {
    return list
        .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<Order>> fetchOrders() async {
    final uri = Uri.parse('$_ordersBase/admin_list.php');

    debugPrint('[FratheliApiService] GET $uri');

    final response = await _client.get(
      uri,
      headers: await _headers(withAuth: true),
    );

    debugPrint('[FratheliApiService] fetchOrders status=${response.statusCode}');
    debugPrint('[FratheliApiService] fetchOrders body=${response.body}');

    if (response.statusCode != 200) {
      _throwHttpError('buscar pedidos', response);
    }

    final decoded = _decodeBody(response);

    if (decoded is List) {
      return _mapList<Order>(decoded, Order.fromJson);
    }

    if (decoded is Map<String, dynamic>) {
      if (decoded['orders'] is List) {
        return _mapList<Order>(decoded['orders'] as List, Order.fromJson);
      }

      if (decoded['data'] is List) {
        return _mapList<Order>(decoded['data'] as List, Order.fromJson);
      }
    }

    throw Exception('Formato inesperado em admin_list.php: ${response.body}');
  }

  Future<Map<String, dynamic>> fetchOrderDetail(String orderId) async {
    final uri = Uri.parse(
      '$_ordersBase/get.php?id=${Uri.encodeComponent(orderId)}',
    );

    debugPrint('[FratheliApiService] GET $uri');

    final response = await _client.get(
      uri,
      headers: await _headers(withAuth: true),
    );

    debugPrint(
      '[FratheliApiService] fetchOrderDetail status=${response.statusCode}',
    );
    debugPrint('[FratheliApiService] fetchOrderDetail body=${response.body}');

    if (response.statusCode != 200) {
      _throwHttpError('buscar detalhes do pedido', response);
    }

    final decoded = _decodeBody(response);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Formato inesperado em get.php: ${response.body}');
    }

    Map<String, dynamic>? orderJson;
    Client? client;

    if (decoded['order'] != null) {
      orderJson = Map<String, dynamic>.from(decoded['order']);
    } else if (decoded['id'] != null || decoded['order_code'] != null) {
      orderJson = Map<String, dynamic>.from(decoded);
    }

    if (orderJson == null) {
      throw Exception('Pedido não encontrado no retorno: ${response.body}');
    }

    if (decoded['items'] is List) {
      orderJson['items'] = decoded['items'];
    }

    if (decoded['client'] != null && decoded['client'] is Map) {
      client = Client.fromJson(Map<String, dynamic>.from(decoded['client']));
    }

    final order = Order.fromJson(orderJson);

    return {
      'order': order,
      'client': client,
    };
  }

  Future<List<Client>> fetchClients() async {
    final uri = Uri.parse('$_base/clients_admin.php');

    debugPrint('[FratheliApiService] GET $uri');

    final response = await _client.get(
      uri,
      headers: await _headers(withAuth: true),
    );

    debugPrint('[FratheliApiService] fetchClients status=${response.statusCode}');
    debugPrint('[FratheliApiService] fetchClients body=${response.body}');

    if (response.statusCode != 200) {
      _throwHttpError('buscar clientes', response);
    }

    final decoded = _decodeBody(response);

    if (decoded is List) {
      return _mapList<Client>(decoded, Client.fromJson);
    }

    if (decoded is Map<String, dynamic>) {
      if (decoded['clients'] is List) {
        return _mapList<Client>(decoded['clients'] as List, Client.fromJson);
      }

      if (decoded['data'] is List) {
        return _mapList<Client>(decoded['data'] as List, Client.fromJson);
      }
    }

    throw Exception('Formato inesperado de clients_admin.php: ${response.body}');
  }

  Future<Map<String, dynamic>> fetchDashboard() async {
    final uri = Uri.parse('$_base/dashboard_admin.php');

    final response = await _client.get(
      uri,
      headers: await _headers(withAuth: true),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Erro HTTP ${response.statusCode} ao buscar dashboard: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is Map<String, dynamic> && decoded['dashboard'] is Map) {
      return Map<String, dynamic>.from(decoded['dashboard']);
    }

    throw Exception('Formato inesperado em dashboard_admin.php: ${response.body}');
  }

  Future<Order> updatePaymentStatus({
    required String orderId,
    required String paymentStatus,
    String paymentProvider = 'PIX_MANUAL',
    String? paymentId,
    List<Map<String, dynamic>>? itemsCostAtSale,
  }) async {
    final uri = Uri.parse('$_ordersBase/admin_update_payment.php');

    final payload = <String, dynamic>{
      'orderId': orderId,
      'paymentStatus': paymentStatus,
      'paymentProvider': paymentProvider,
      'paymentId': paymentId,
      if (itemsCostAtSale != null) 'itemsCostAtSale': itemsCostAtSale,
    };

    debugPrint('[FratheliApiService] POST $uri');
    debugPrint(
      '[FratheliApiService] updatePaymentStatus payload=${jsonEncode(payload)}',
    );

    final response = await _client.post(
      uri,
      headers: await _headers(withAuth: true),
      body: jsonEncode(payload),
    );

    debugPrint(
      '[FratheliApiService] updatePaymentStatus status=${response.statusCode}',
    );
    debugPrint(
      '[FratheliApiService] updatePaymentStatus body=${response.body}',
    );

    if (response.statusCode != 200) {
      _throwHttpError('atualizar pagamento', response);
    }

    final data = _decodeBody(response);

    if (data is! Map<String, dynamic>) {
      throw Exception('Resposta inesperada da API: ${response.body}');
    }

    if (data['success'] != true) {
      throw Exception('Falha na API: ${data['error'] ?? 'erro desconhecido'}');
    }

    return Order.fromJson(Map<String, dynamic>.from(data['order']));
  }

  Future<Order> updateShippingStatus({
    required String orderId,
    required String shippingStatus,
  }) async {
    final uri = Uri.parse('$_ordersBase/admin_update_shipping.php');

    final payload = <String, dynamic>{
      'orderId': orderId,
      'shippingStatus': shippingStatus,
    };

    debugPrint('[FratheliApiService] POST $uri');
    debugPrint(
      '[FratheliApiService] updateShippingStatus payload=${jsonEncode(payload)}',
    );

    final response = await _client.post(
      uri,
      headers: await _headers(withAuth: true),
      body: jsonEncode(payload),
    );

    debugPrint(
      '[FratheliApiService] updateShippingStatus status=${response.statusCode}',
    );
    debugPrint(
      '[FratheliApiService] updateShippingStatus body=${response.body}',
    );

    if (response.statusCode != 200) {
      _throwHttpError('atualizar status de envio', response);
    }

    final data = _decodeBody(response);

    if (data is! Map<String, dynamic>) {
      throw Exception('Resposta inesperada da API: ${response.body}');
    }

    if (data['success'] != true) {
      throw Exception('Falha na API: ${data['error'] ?? 'erro desconhecido'}');
    }

    return Order.fromJson(Map<String, dynamic>.from(data['order']));
  }

  Future<void> deleteOrder(String orderId) async {
    final uri = Uri.parse('$_ordersBase/admin_delete.php');

    final payload = {
      'orderId': orderId,
    };

    debugPrint('[FratheliApiService] POST $uri');
    debugPrint('[FratheliApiService] deleteOrder payload=${jsonEncode(payload)}');

    final response = await _client.post(
      uri,
      headers: await _headers(withAuth: true),
      body: jsonEncode(payload),
    );

    debugPrint('[FratheliApiService] deleteOrder status=${response.statusCode}');
    debugPrint('[FratheliApiService] deleteOrder body=${response.body}');

    if (response.statusCode != 200) {
      throw Exception(
        'Falha ao excluir pedido (HTTP ${response.statusCode}): ${response.body}',
      );
    }

    final data = _decodeBody(response);

    if (data is! Map<String, dynamic> || data['success'] != true) {
      throw Exception('Erro ao excluir pedido: ${response.body}');
    }
  }

  void dispose() {
    _client.close();
  }
}