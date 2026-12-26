import 'client.dart';

class OrderItem {
  final String sku;
  final String name;
  final int qty;
  final double unitPrice;
  final String? grind;
  final double? unitCostAtSale;
  final int? gramsAtSale;

  OrderItem({
    required this.sku,
    required this.name,
    required this.qty,
    required this.unitPrice,
    this.grind,
    this.unitCostAtSale,
    this.gramsAtSale,
  });

  static String? _extractGrindFromName(String name) {
    final m = RegExp(
      r'\((GRÃO|GRAO|MOÍDO|MOIDO)\)',
      caseSensitive: false,
    ).firstMatch(name);

    if (m == null) return null;

    final v = (m.group(1) ?? '').toUpperCase();
    if (v.contains('GRA')) return 'Grão';
    if (v.contains('MOI')) return 'Moído';
    return null;
  }

  static String _stripGrindFromName(String name) {
    return name
        .replaceAll(
          RegExp(r'\s*\((GRÃO|GRAO|MOÍDO|MOIDO)\)\s*', caseSensitive: false),
          '',
        )
        .trim();
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    double? parseDoubleNullable(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    int? parseIntNullable(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    final rawName = (json['name'] ?? '').toString();
    final grindFromField = json['grind']?.toString();
    final grindFromName = _extractGrindFromName(rawName);

    final finalGrind =
        (grindFromField != null && grindFromField.trim().isNotEmpty)
            ? grindFromField.trim()
            : grindFromName;

    final cleanName = _stripGrindFromName(rawName);

    return OrderItem(
      sku: (json['sku'] ?? '').toString(),
      name: cleanName,
      qty: parseInt(json['qty']),
      unitPrice: parseDouble(json['unitPrice'] ?? json['unit_price']),
      grind: finalGrind,
      unitCostAtSale: parseDoubleNullable(
        json['unitCostAtSale'] ?? json['unit_cost_at_sale'],
      ),
      gramsAtSale: parseIntNullable(json['gramsAtSale'] ?? json['grams_at_sale']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sku': sku,
      'name': name,
      'qty': qty,
      'unitPrice': unitPrice,
      if (grind != null && grind!.isNotEmpty) 'grind': grind,
      if (unitCostAtSale != null) 'unitCostAtSale': unitCostAtSale,
      if (gramsAtSale != null) 'gramsAtSale': gramsAtSale,
    };
  }

  double get total => qty * unitPrice;
}

class Order {
  final String id;
  final String clientId;
  final List<OrderItem> items;
  final double subtotal;
  final double shipping;
  final double total;
  final String paymentProvider;
  final String? paymentId;
  final String paymentStatus;
  final String shippingStatus;
  final String? freightService;
  final String? freightDeadline;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  Client? client;

  Order({
    required this.id,
    required this.clientId,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.total,
    required this.paymentProvider,
    required this.paymentId,
    required this.paymentStatus,
    required this.shippingStatus,
    required this.createdAt,
    required this.updatedAt,
    this.freightService,
    this.freightDeadline,
    this.client,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    final paymentStatus =
        (json['paymentStatus'] ?? json['payment_status'] ?? '').toString();

    String shippingStatus =
        (json['shippingStatus'] ?? json['shipping_status'] ?? '').toString();
    if (shippingStatus.isEmpty) {
      shippingStatus = paymentStatus.toUpperCase() == 'PAGO'
          ? 'EM_SEPARACAO'
          : 'AGUARDANDO_PAGAMENTO';
    }

    final itemsJson = (json['items'] as List?) ?? const [];

    return Order(
      id: (json['id'] ?? json['order_code'] ?? '').toString(),
      clientId: (json['clientId'] ?? json['client_code'] ?? '').toString(),
      items: itemsJson
          .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      subtotal: parseDouble(json['subtotal']),
      shipping: parseDouble(json['shipping']),
      total: parseDouble(json['total']),
      paymentProvider:
          (json['paymentProvider'] ?? json['payment_provider'] ?? '').toString(),
      paymentId: (json['paymentId'] ?? json['payment_id'])?.toString(),
      paymentStatus: paymentStatus,
      shippingStatus: shippingStatus,
      freightService: (json['freightService'] ??
              json['shippingService'] ??
              json['shipping_service'])
          ?.toString(),
      freightDeadline: (json['freightDeadline'] ??
              json['shippingDeadline'] ??
              json['shipping_deadline'])
          ?.toString(),
      createdAt: DateTime.tryParse(
        (json['createdAt'] ?? json['created_at'] ?? '').toString(),
      ),
      updatedAt: DateTime.tryParse(
        (json['updatedAt'] ?? json['updated_at'] ?? '').toString(),
      ),
    );
  }

  int get totalItems => items.fold<int>(0, (sum, item) => sum + item.qty);
}
