class UserModel {
  String userId;
  String userName;
  String firstName;
  String email;
  String lastName;
  String type;
  String phoneNumber;
  String countryCode;
  String referredBy;
  bool phoneVerified;
  int permissionLevel;

  UserModel({
    required this.userId,
    required this.userName,
    required this.firstName,
    required this.email,
    required this.lastName,
    required this.type,
    required this.phoneNumber,
    required this.countryCode,
    required this.referredBy,
    required this.phoneVerified,
    required this.permissionLevel,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      firstName: json['firstName'] ?? '',
      email: json['email'] ?? '',
      lastName: json['lastName'] ?? '',
      type: json['type'] ?? 'user',
      phoneNumber: json['phoneNumber'] ?? '',
      countryCode: json['countryCode'] ?? '',
      referredBy: json['referredBy'] ?? '',
      phoneVerified: json['phoneVerified'] == true,
      permissionLevel: json['permissionLevel'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'firstName': firstName,
      'email': email,
      'lastName': lastName,
      'type': type,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'referredBy': referredBy,
      'phoneVerified': phoneVerified,
      'permissionLevel': permissionLevel,
    };
  }
}
