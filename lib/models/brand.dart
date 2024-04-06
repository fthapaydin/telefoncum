class Brand {
  int id;
  String name;
  String deviceCount;

  Brand({required this.id, required this.name, required this.deviceCount});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'],
      name: json['name'],
      deviceCount: json['device_count'],
    );
  }
}
