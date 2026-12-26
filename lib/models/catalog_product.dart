class WeightOption {
  final int grams;
  final double price;
  final String sku;
  final double? originalPrice;
  final String? imagePath;

  const WeightOption({
    required this.grams,
    required this.price,
    required this.sku,
    this.originalPrice,
    this.imagePath,
  });

  static const allowed = [250, 500, 1000];

  static String label(int grams) => grams == 1000 ? '1 kg' : '$grams g';

  static int? parseGrams(String? value) {
    final match = RegExp(r'(\d+(?:[.,]\d+)?)\s*(kg|g)$',
        caseSensitive: false).firstMatch((value ?? '').trim());
    if (match == null) return null;
    final number = double.tryParse(match.group(1)!.replaceAll(',', '.'));
    if (number == null || !number.isFinite || number <= 0) return null;
    return (number * (match.group(2)!.toLowerCase() == 'kg' ? 1000 : 1)).round();
  }

  static List<WeightOption> fromList(dynamic raw) {
    if (raw is! List) return const [];
    final options = <WeightOption>[];
    final usedGrams = <int>{};
    final usedSkus = <String>{};
    for (final item in raw.whereType<Map>()) {
      final grams = int.tryParse(item['grams'].toString());
      final price = double.tryParse(item['price'].toString());
      final sku = (item['sku'] ?? '').toString().trim();
      final original = double.tryParse(item['originalPrice'].toString());
      if (grams == null || !allowed.contains(grams) ||
          price == null || !price.isFinite || price <= 0 ||
          sku.isEmpty || usedGrams.contains(grams) || usedSkus.contains(sku)) {
        continue;
      }
      usedGrams.add(grams);
      usedSkus.add(sku);
      options.add(WeightOption(grams: grams, price: price, sku: sku,
        imagePath: item['imagePath']?.toString(),
        originalPrice: original != null && original.isFinite && original > price
            ? original : null));
    }
    return options;
  }

  Map<String, dynamic> toJson() => {
    'grams': grams, 'price': price, 'sku': sku,
    if (originalPrice != null) 'originalPrice': originalPrice,
    if (imagePath != null && imagePath!.isNotEmpty) 'imagePath': imagePath,
  };
}

class CatalogProduct {
  String sku;
  String name;
  String description;
  String imagePath;
  String pricingName;
  double fallbackPrice;
  double? originalPrice;
  String tag;
  bool tagAlt;
  String meta;
  bool inStock;

  // 🔥 NOVOS CAMPOS
  List<String> grindOptions;   // ["Grão", "Moído"], ["Moído"], etc
  List<WeightOption> weightOptions;
  final Map<String, dynamic> extraFields;
  String? defaultGrind;        // "Grão" ou "Moído"

  CatalogProduct({
    required this.sku,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.pricingName,
    required this.fallbackPrice,
    this.originalPrice,
    required this.tag,
    required this.tagAlt,
    required this.meta,
    required this.inStock,
    this.grindOptions = const ['Grão', 'Moído'],   // 🔥 default vazio
    this.weightOptions = const [],
    this.extraFields = const {},
    this.defaultGrind,             // 🔥 pode ser null
  });

  factory CatalogProduct.fromJson(Map<String, dynamic> json) {
    return CatalogProduct(
      sku: json['sku'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imagePath: json['imagePath'] ?? '',
      pricingName: json['pricingName'] ?? '',
      fallbackPrice: (json['fallbackPrice'] ?? 0).toDouble(),
      originalPrice: json['originalPrice'] != null
          ? (json['originalPrice'] as num).toDouble()
          : null,
      tag: json['tag'] ?? '',
      tagAlt: json['tagAlt'] ?? false,
      meta: json['meta'] ?? '',
      inStock: json['inStock'] ?? true,

      // 🔥 NOVOS
      grindOptions: (json['grindOptions'] as List?)
          ?.map((e) => e.toString())
          .toList() ??
          const ['Grão', 'Moído'],
      defaultGrind: json['defaultGrind'] as String?,
      weightOptions: WeightOption.fromList(json['weightOptions']),
      extraFields: Map<String, dynamic>.from(json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...extraFields,
      'sku': sku,
      'name': name,
      'description': description,
      'imagePath': imagePath,
      'pricingName': pricingName,
      'fallbackPrice': fallbackPrice,
      'originalPrice': originalPrice,
      'tag': tag,
      'tagAlt': tagAlt,
      'meta': meta,
      'inStock': inStock,

      // 🔥 NOVOS
      'grindOptions': grindOptions,
      'defaultGrind': defaultGrind,
      'weightOptions': weightOptions.map((option) => option.toJson()).toList(),
    };
  }
}
