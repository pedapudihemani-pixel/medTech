enum UserRole { buyer, vendor }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? hospitalName;
  final String? hospitalRegNo;
  final int? bedCount;
  final String? companyName;
  final String? businessType; // Manufacturer, Distributor, Authorized Dealer, Importer
  final List<String> certifications;
  final String? phone;
  final String? address;
  final bool isVerified;
  final String? avatarUrl;
  final String? gstin;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.hospitalName,
    this.hospitalRegNo,
    this.bedCount,
    this.companyName,
    this.businessType,
    this.certifications = const ['ISO 13485', 'CDSCO Registered', 'CE Certified'],
    this.phone,
    this.address,
    this.isVerified = true,
    this.avatarUrl,
    this.gstin,
  });

  bool get isBuyer => role == UserRole.buyer;
  bool get isVendor => role == UserRole.vendor;

  /// Organisation name shown across the app.
  String get organisation => (isVendor ? companyName : hospitalName) ?? name;

  String get roleDisplay => isVendor ? 'Medical Equipment Supplier' : 'Hospital Procurement Lead';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    final roleStr = (json['role'] as String? ?? 'buyer').toLowerCase();
    final role = roleStr == 'vendor' ? UserRole.vendor : UserRole.buyer;

    List<String> certs = const ['ISO 13485', 'CDSCO Registered', 'CE Certified'];
    if (json['certifications'] is List) {
      certs = (json['certifications'] as List).map((e) => e.toString()).toList();
    }

    int? beds;
    if (json['bedCount'] != null) {
      if (json['bedCount'] is int) {
        beds = json['bedCount'] as int;
      } else {
        beds = int.tryParse(json['bedCount'].toString());
      }
    }

    return AppUser(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: role,
      hospitalName: json['hospitalName']?.toString(),
      hospitalRegNo: json['hospitalRegNo']?.toString(),
      bedCount: beds,
      companyName: json['companyName']?.toString(),
      businessType: json['businessType']?.toString(),
      certifications: certs,
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
      isVerified: json['isVerified'] == true,
      avatarUrl: json['avatarUrl']?.toString(),
      gstin: json['gstin']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role == UserRole.vendor ? 'vendor' : 'buyer',
      'hospitalName': hospitalName,
      'hospitalRegNo': hospitalRegNo,
      'bedCount': bedCount,
      'companyName': companyName,
      'businessType': businessType,
      'certifications': certifications,
      'phone': phone,
      'address': address,
      'isVerified': isVerified,
      'avatarUrl': avatarUrl,
      'gstin': gstin,
    };
  }

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? hospitalName,
    String? hospitalRegNo,
    int? bedCount,
    String? companyName,
    String? businessType,
    List<String>? certifications,
    String? phone,
    String? address,
    bool? isVerified,
    String? avatarUrl,
    String? gstin,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      hospitalName: hospitalName ?? this.hospitalName,
      hospitalRegNo: hospitalRegNo ?? this.hospitalRegNo,
      bedCount: bedCount ?? this.bedCount,
      companyName: companyName ?? this.companyName,
      businessType: businessType ?? this.businessType,
      certifications: certifications ?? this.certifications,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isVerified: isVerified ?? this.isVerified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gstin: gstin ?? this.gstin,
    );
  }
}
