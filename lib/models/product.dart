import 'package:telefoncum/models/device.dart';
import 'package:telefoncum/models/user.dart';

class Product {
  int id;
  String warranty;
  String purchasedPrice;
  String sellingPrice;
  String estimatedSellingPrice;
  String dateOfPurchase;
  String checkLocal;
  String checkBox;
  String checkSecondHand;
  String checkSelled;
  String accessories;
  String descriptions;
  Device device;
  User user;
  String createDate;
  String updateDate;

  Product({
    required this.id,
    required this.warranty,
    required this.purchasedPrice,
    required this.sellingPrice,
    required this.estimatedSellingPrice,
    required this.dateOfPurchase,
    required this.checkLocal,
    required this.checkBox,
    required this.checkSecondHand,
    required this.checkSelled,
    required this.accessories,
    required this.descriptions,
    required this.device,
    required this.user,
    required this.createDate,
    required this.updateDate,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      warranty: json['warranty'],
      purchasedPrice: json['purchased_price'],
      sellingPrice: json['selling_price'],
      estimatedSellingPrice: json['estimated_selling_price'],
      dateOfPurchase: json['date_of_purchase'],
      checkLocal: json['is_local'],
      checkBox: json['is_box'],
      checkSecondHand: json['is_second_hand'],
      checkSelled: json['is_selled'],
      accessories: json['accessories'],
      descriptions: json['descriptions'],
      device: Device.fromJson(json['product']),
      user: User.fromJson(json['user']),
      createDate: json['created_at'],
      updateDate: json['updated_at'],
    );
  }
}
