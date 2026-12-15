/// GST state option returned by `GET /api/Gst/states`.
class GstStateOption {
  final String code;
  final String name;

  const GstStateOption({
    required this.code,
    required this.name,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GstStateOption && code == other.code && name == other.name;

  @override
  int get hashCode => Object.hash(code, name);
}

/// Pure Dart business/GST billing profile matching `/api/Gst/billing-profile`.
class BillingProfile {
  final String businessName;
  final String address;
  final String city;
  final String pincode;
  final String stateCode;
  final String gstin;
  final String pan;
  final String phone;
  final String email;

  const BillingProfile({
    this.businessName = '',
    this.address = '',
    this.city = '',
    this.pincode = '',
    this.stateCode = '',
    this.gstin = '',
    this.pan = '',
    this.phone = '',
    this.email = '',
  });

  BillingProfile copyWith({
    String? businessName,
    String? address,
    String? city,
    String? pincode,
    String? stateCode,
    String? gstin,
    String? pan,
    String? phone,
    String? email,
  }) {
    return BillingProfile(
      businessName: businessName ?? this.businessName,
      address: address ?? this.address,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      stateCode: stateCode ?? this.stateCode,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      phone: phone ?? this.phone,
      email: email ?? this.email,
    );
  }

  Map<String, dynamic> toJson() => {
        'businessName': businessName.trim(),
        'address': address.trim(),
        'city': city.trim(),
        'pincode': pincode.trim(),
        'stateCode': stateCode.trim(),
        'gstin': gstin.trim().toUpperCase(),
        'pan': pan.trim().toUpperCase(),
        'phone': phone.trim(),
        'email': email.trim(),
      };
}
