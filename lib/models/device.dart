class Device {
  String name;
  String brand;
  String os;
  String processor;
  String internalMemory;
  String screenSize;
  String ramMemory;
  String backCamera;
  String frontCamera;
  String battery;
  int? id;

  Device(
      {required this.name,
      required this.brand,
      required this.os,
      required this.processor,
      required this.internalMemory,
      required this.screenSize,
      required this.ramMemory,
      required this.backCamera,
      required this.frontCamera,
      required this.battery,
      this.id});

  factory Device.fromJson(Map<String, dynamic> json) {
    return Device(
      name: json['name'],
      brand: json['brand'],
      os: json['os'],
      processor: json['processor'],
      internalMemory: json['internal_memory'],
      screenSize: json['screen_size'],
      ramMemory: json['ram_memory'],
      backCamera: json['back_camera'],
      frontCamera: json['front_camera'],
      battery: json['battery'],
      id: json['id'],
    );
  }
}