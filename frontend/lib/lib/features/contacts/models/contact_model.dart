class ContactModel {
  final int? id;
  final int? parentId;
  final String name;
  final String contactType; // 'PERSON' or 'COMPANY'
  final String? email;
  final String? phone;
  final String? mobile;
  final String? website;
  final String? jobTitle;
  final String? tinNumber;
  final String? internalRef;
  final String? imageUrl;
  final String? street;
  final String? city;
  final String? region;
  final String country;
  final bool isCustomer;
  final bool isSupplier;
  final bool active;
  final String? notes;
  final List<ContactModel> children;

  const ContactModel({
    this.id,
    this.parentId,
    required this.name,
    this.contactType = 'COMPANY',
    this.email,
    this.phone,
    this.mobile,
    this.website,
    this.jobTitle,
    this.tinNumber,
    this.internalRef,
    this.imageUrl,
    this.street,
    this.city,
    this.region,
    this.country = 'Ethiopia',
    this.isCustomer = false,
    this.isSupplier = false,
    this.active = true,
    this.notes,
    this.children = const [],
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    final rawChildren = json['children'] as List<dynamic>?;
    final parentMap = json['parent'] as Map<String, dynamic>?;
    return ContactModel(
      id: json['id'] as int?,
      parentId: parentMap != null ? parentMap['id'] as int? : (json['parentId'] as int?),
      name: (json['name'] as String?) ?? '',
      contactType: (json['contactType'] as String?) ?? 'COMPANY',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      mobile: json['mobile'] as String?,
      website: json['website'] as String?,
      jobTitle: json['jobTitle'] as String?,
      tinNumber: json['tinNumber'] as String?,
      internalRef: json['internalRef'] as String?,
      imageUrl: json['imageUrl'] as String?,
      street: json['street'] as String?,
      city: json['city'] as String?,
      region: json['region'] as String?,
      country: (json['country'] as String?) ?? 'Ethiopia',
      isCustomer: (json['customer'] as bool?) ?? (json['isCustomer'] as bool?) ?? false,
      isSupplier: (json['supplier'] as bool?) ?? (json['isSupplier'] as bool?) ?? false,
      active: (json['active'] as bool?) ?? true,
      notes: json['notes'] as String?,
      children: rawChildren == null
          ? const []
          : rawChildren
              .whereType<Map<String, dynamic>>()
              .map(ContactModel.fromJson)
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'contactType': contactType,
      'email': email,
      'phone': phone,
      'mobile': mobile,
      'website': website,
      'jobTitle': jobTitle,
      'tinNumber': tinNumber,
      'internalRef': internalRef,
      'imageUrl': imageUrl,
      'street': street,
      'city': city,
      'region': region,
      'country': country,
      'customer': isCustomer,
      'supplier': isSupplier,
      'active': active,
      'notes': notes,
    };
  }

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
