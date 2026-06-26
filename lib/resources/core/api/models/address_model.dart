class CustomerAddressModel {
  final String id;
  final String label; // e.g., "Home", "Office"
  final String fullName;
  final String phoneNumber;
  final String country;
  final String city;
  final String? area;
  final String street;
  final String? building;
  final String? floor;
  final String? apartment;
  final String? postalCode;
  final String? notes;
  final bool isDefault;

  CustomerAddressModel({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phoneNumber,
    required this.country,
    required this.city,
    this.area,
    required this.street,
    this.building,
    this.floor,
    this.apartment,
    this.postalCode,
    this.notes,
    required this.isDefault,
  });

  // Maps incoming JSON from Mohammed's api/addresses responses
  factory CustomerAddressModel.fromMap(Map<String, dynamic> map) {
    return CustomerAddressModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      country: map['country'] ?? '',
      city: map['city'] ?? '',
      area: map['area'],
      street: map['street'] ?? '',
      building: map['building'],
      floor: map['floor'],
      apartment: map['apartment'],
      postalCode: map['postalCode'],
      notes: map['notes'],
      isDefault: map['isDefault'] ?? false,
    );
  }

  // Packs fields cleanly into a map to submit as a CreateAddressRequest payload
  Map<String, dynamic> toCreateRequestMap() {
    return {
      'label': label.trim(),
      'fullName': fullName.trim(),
      'phoneNumber': phoneNumber.trim(),
      'country': country.trim(),
      'city': city.trim(),
      'area': area?.trim().isEmpty == true ? null : area?.trim(),
      'street': street.trim(),
      'building': building?.trim().isEmpty == true ? null : building?.trim(),
      'floor': floor?.trim().isEmpty == true ? null : floor?.trim(),
      'apartment': apartment?.trim().isEmpty == true ? null : apartment?.trim(),
      'postalCode': postalCode?.trim().isEmpty == true ? null : postalCode?.trim(),
      'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
      'isDefault': isDefault,
    };
  }

  // --- NEW: Safely formats the address for the UI to prevent "null" from displaying ---
  String get formattedAddress {
    return [street, area, city]
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(', ');
  }
}