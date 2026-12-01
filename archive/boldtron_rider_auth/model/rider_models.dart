/// How the rider works with Boldtron.
enum RiderType {
  /// Independent rider using their own motorcycle.
  ownBike,

  /// Boldtron fleet rider using an assigned motorcycle.
  fleet;

  String get label => switch (this) {
    RiderType.ownBike => 'Independent Rider',
    RiderType.fleet => 'Boldtron Fleet Rider',
  };
}

/// Where the rider is in onboarding. Saved locally so the app reopens on the
/// right screen.
enum RiderStatus {
  none,
  pendingReview,
  approved,
  active;

  static RiderStatus fromName(String? name) => RiderStatus.values.firstWhere(
    (e) => e.name == name,
    orElse: () => RiderStatus.none,
  );
}

class RiderProfile {
  RiderProfile({
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.city = '',
    this.state = '',
    this.riderId = '',
    this.riderType,
  });

  String fullName;
  String phone;
  String email;
  String address;
  String city;
  String state;
  String riderId;
  RiderType? riderType;

  String get firstName =>
      fullName.trim().isEmpty ? 'Rider' : fullName.trim().split(' ').first;

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'phone': phone,
    'email': email,
    'address': address,
    'city': city,
    'state': state,
    'riderId': riderId,
    'riderType': riderType?.name,
  };

  factory RiderProfile.fromJson(Map<String, dynamic> json) => RiderProfile(
    fullName: json['fullName'] ?? '',
    phone: json['phone'] ?? '',
    email: json['email'] ?? '',
    address: json['address'] ?? '',
    city: json['city'] ?? '',
    state: json['state'] ?? '',
    riderId: json['riderId'] ?? '',
    riderType: RiderType.values
        .where((e) => e.name == json['riderType'])
        .firstOrNull,
  );
}

class MotorcycleInfo {
  MotorcycleInfo({
    this.make = '',
    this.model = '',
    this.plateNumber = '',
    this.color = '',
    this.year,
  });

  String make;
  String model;
  String plateNumber;
  String color;
  int? year;

  String get summary => [
    '$make $model'.trim(),
    plateNumber,
  ].where((e) => e.isNotEmpty).join(' · ');

  Map<String, dynamic> toJson() => {
    'make': make,
    'model': model,
    'plateNumber': plateNumber,
    'color': color,
    'year': year,
  };
}

/// Documents the rider must upload in "Verify your rider profile".
enum RiderDocumentType {
  identity('Identity Document'),
  driving('Rider / Driving Document'),
  motorcycle('Motorcycle Document'),
  additional('Additional Required Document');

  const RiderDocumentType(this.label);
  final String label;
}

enum UploadStatus { notUploaded, uploading, uploaded, failed }

class RiderDocument {
  RiderDocument(this.type);

  final RiderDocumentType type;
  UploadStatus status = UploadStatus.notUploaded;
  double progress = 0;
  String? fileName;
  int? sizeBytes;
  String? error;

  String get statusText => switch (status) {
    UploadStatus.notUploaded => 'Not uploaded',
    UploadStatus.uploading => 'Uploading...',
    UploadStatus.uploaded =>
      '${fileName ?? 'document'} · ${_formatSize(sizeBytes ?? 0)}',
    UploadStatus.failed => error ?? 'Upload failed',
  };

  static String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).ceil()} KB';
  }
}

/// Rider record returned when a fleet rider enters their invitation code.
class FleetRiderDetails {
  const FleetRiderDetails({
    required this.name,
    required this.riderId,
    required this.maskedPhone,
    required this.riderType,
    required this.status,
    required this.motorcycle,
  });

  final String name;
  final String riderId;
  final String maskedPhone;
  final String riderType;
  final String status;
  final String motorcycle;

  factory FleetRiderDetails.fromJson(Map<String, dynamic> json) =>
      FleetRiderDetails(
        name: json['name'] ?? '',
        riderId: json['riderId'] ?? '',
        maskedPhone: json['phone'] ?? '',
        riderType: json['riderType'] ?? '',
        status: json['status'] ?? '',
        motorcycle: json['motorcycle'] ?? '',
      );
}

/// Where the user picks a document from.
enum UploadSource { camera, gallery, files }
