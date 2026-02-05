class AddressModel {
  final String name;
  final String phone;
  final String pincode;
  final String state;
  final String city;
  final String houseNo;
  final String street;
  final String landmark;
  final bool defaultaddress;
  final String addresstype;



  AddressModel({
    required this.name,
    required this.phone,
    required this.pincode,
    required this.state,
    required this.landmark,
    required this.houseNo,
    required this.street,
    required this.city,
    required this.addresstype,
    required this.defaultaddress

  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'houseNo': houseNo,
      'street': street,
      'city': city,
      'pincode': pincode,
      'state':state,
      'landmark':landmark,
      'addresstype':addresstype,
      'defaultaddress':defaultaddress
    };
  }
  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      houseNo: map['houseNo'] ?? '',
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      pincode: map['pincode'] ?? '',
      state: map['state'] ?? '',
      landmark: map['landmark'] ?? '',
      addresstype: map['addresstype'] ?? '',
      defaultaddress: map['defaultaddress'] ?? false,
    );
  }

}
