class DeviceInfoModel {
  String deviceId;
  String name;
  String model;
  String os;

  DeviceInfoModel({
    required this.deviceId,
    required this.name,
    required this.model,
    required this.os,
  });

  Map toJson() {
    return {"deviceId": deviceId, "name": name, "model": model, "os": os};
  }

  factory DeviceInfoModel.fromJson(Map<String, dynamic> json) =>
      DeviceInfoModel(
        deviceId: json["deviceId"],
        name: json["name"],
        model: json["model"],
        os: json["os"],
      );
}
