class Address {
  final String street;
  final String number;
  final String neighborhood;
  final String city;
  final String state;
  final String cep;

  Address({
    required this.street,
    required this.number,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.cep,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: (json['street'] ?? '').toString(),
      number: (json['number'] ?? '').toString(),
      neighborhood: (json['neighborhood'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      state: (json['state'] ?? '').toString(),
      cep: (json['cep'] ?? '').toString(),
    );
  }
}

class Client {
  final String id;
  final String name;
  final String cpf;
  final String phone;
  final String email;
  final Address address;
  final DateTime? createdAt;

  Client({
    required this.id,
    required this.name,
    required this.cpf,
    required this.phone,
    required this.email,
    required this.address,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: (json['id'] ?? json['clientId'] ?? json['client_code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      cpf: (json['cpf'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: Address.fromJson(
        Map<String, dynamic>.from((json['address'] ?? const {}) as Map),
      ),
      createdAt: DateTime.tryParse(
        (json['createdAt'] ?? json['created_at'] ?? '').toString(),
      ),
    );
  }
}
