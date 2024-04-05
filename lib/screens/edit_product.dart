import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:http/http.dart' as http;
import 'package:telefoncum/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/models/product.dart';

class ProductEditScreen extends StatefulWidget {
  final Product product;

  ProductEditScreen({required this.product});

  @override
  _ProductEditScreenState createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  late TextEditingController nameController;
  late TextEditingController internalMemoryController;
  late TextEditingController batteryController;
  late TextEditingController screenSizeController;
  late TextEditingController purchasedPriceController;
  late TextEditingController estimatedSellingPriceController;
  late TextEditingController warrantyController;
  late TextEditingController sellingPriceController;
  late TextEditingController dateOfPurchaseController;
  late TextEditingController accessoriesController;
  late TextEditingController descriptionsController;
  final authController = Get.put(AuthController());

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.product.device.name,
    );
    internalMemoryController =
        TextEditingController(text: widget.product.device.internalMemory);
    batteryController =
        TextEditingController(text: widget.product.device.battery);
    screenSizeController =
        TextEditingController(text: widget.product.device.screenSize);
    purchasedPriceController =
        TextEditingController(text: widget.product.purchasedPrice);
    estimatedSellingPriceController =
        TextEditingController(text: widget.product.estimatedSellingPrice);
    warrantyController = TextEditingController(text: widget.product.warranty);
    dateOfPurchaseController =
        TextEditingController(text: widget.product.dateOfPurchase);
    accessoriesController =
        TextEditingController(text: widget.product.accessories);
    descriptionsController =
        TextEditingController(text: widget.product.descriptions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ürün Düzenleme'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildDetailRow('Ürün Adı', nameController, true),
              buildDetailRow('Dahili Hafıza', internalMemoryController, true),
              buildDetailRow('Batarya', batteryController, true),
              buildDetailRow('Ekran Boyutu', screenSizeController, true),
              buildDetailRow('Alım Fiyatı', purchasedPriceController, false),
              buildDetailRow('Tahmini Satış Fiyatı',
                  estimatedSellingPriceController, false),
              buildDetailRow('Garanti Durumu', warrantyController, false),
              buildDetailRow('Aksesuarlar', accessoriesController, false),
              buildDetailRow('Açıklamalar', descriptionsController, false),
              SizedBox(height: 16.0),
              Row(
                children: [
                  ElevatedButton(
                    style: ButtonStyle(
                      foregroundColor: MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                          return Colors.white;
                        },
                      ),
                      backgroundColor:
                          MaterialStateProperty.resolveWith((states) {
                        return Colors.green;
                      }),
                    ),
                    onPressed: () {
                      //_editProduct();
                    },
                    child: Text('Satıldı'),
                  ),
                  SizedBox(
                    width: 16.0,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      _editProduct();
                    },
                    child: Text('Ürün Düzenle'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDetailRow(
      String label, TextEditingController controller, bool isReadOnly) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0),
            ),
          ),
          Expanded(
            flex: 2,
            child: TextField(
              readOnly: isReadOnly,
              controller: controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editProduct() async {
    final editedProduct = {
      "product_id": widget.product.id,
      "warranty": warrantyController.text,
      "purchased_price": purchasedPriceController.text,
      "estimated_selling_price": estimatedSellingPriceController.text,
      "date_of_purchase": dateOfPurchaseController.text,
      "is_local": "1",
      "is_box": "0",
      "is_second_hand": "1",
      "accessories": accessoriesController.text,
      "descriptions": descriptionsController.text,
    };

    try {
      final response = await http.put(
        Uri.parse('${ConfigConstant.baseUrl}/product'),
        headers: {
          'Authorization': 'Bearer ${authController.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: jsonEncode(editedProduct),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context, editedProduct);
      } else {}
    } catch (error) {}
  }
}
