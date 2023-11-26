
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewProductFragment extends StatefulWidget {
  final String token;
   
   NewProductFragment({required this.token});
  @override
  _NewProductFragmentState createState() => _NewProductFragmentState();
}

class _NewProductFragmentState extends State<NewProductFragment> {
  TextEditingController nameController = TextEditingController();
  TextEditingController brandController = TextEditingController();
  TextEditingController osController = TextEditingController();
  TextEditingController processorController = TextEditingController();
  TextEditingController internalMemoryController = TextEditingController();
  TextEditingController screenSizeController = TextEditingController();
  TextEditingController ramMemoryController = TextEditingController();
  TextEditingController backCameraController = TextEditingController();
  TextEditingController frontCameraController = TextEditingController();
  TextEditingController colorController = TextEditingController();
  TextEditingController batteryController = TextEditingController();
  TextEditingController warrantyController = TextEditingController();
  TextEditingController purchasedPriceController = TextEditingController();
  TextEditingController sellingPriceController = TextEditingController();
  TextEditingController estimatedSellingPriceController = TextEditingController();
  TextEditingController dateOfPurchaseController = TextEditingController();
  TextEditingController isLocalController = TextEditingController();
  TextEditingController isBoxController = TextEditingController();
  TextEditingController isSecondHandController = TextEditingController();
  TextEditingController accessoriesController = TextEditingController();
  TextEditingController descriptionsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yeni Ürün Ekle Fragment'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Details
              _buildTextField(nameController, 'Product Name'),
              _buildTextField(brandController, 'Brand'),
              _buildTextField(osController, 'Operating System'),
              _buildTextField(processorController, 'Processor'),
              _buildTextField(internalMemoryController, 'Internal Memory'),
              _buildTextField(screenSizeController, 'Screen Size'),
              _buildTextField(ramMemoryController, 'RAM Memory'),
              _buildTextField(backCameraController, 'Back Camera'),
              _buildTextField(frontCameraController, 'Front Camera'),
              _buildTextField(colorController, 'Color'),
              _buildTextField(batteryController, 'Battery'),
              _buildTextField(warrantyController, 'Warranty'),
              _buildTextField(purchasedPriceController, 'Purchased Price'),
              _buildTextField(sellingPriceController, 'Selling Price'),
              _buildTextField(estimatedSellingPriceController, 'Estimated Selling Price'),
              _buildTextField(dateOfPurchaseController, 'Date of Purchase'),
              _buildTextField(isLocalController, 'Is Local'),
              _buildTextField(isBoxController, 'Is Box'),
              _buildTextField(isSecondHandController, 'Is Second Hand'),
              _buildTextField(accessoriesController, 'Accessories'),
              _buildTextField(descriptionsController, 'Descriptions'),

              SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: () {
                  _createNewProduct();
                },
                child: Text('Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String labelText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> _createNewProduct() async {
    final url = Uri.parse('https://alikvkli.dev/api/product');

    final Map<String, dynamic> newProduct = {
      "warranty": warrantyController.text,
      "purchased_price": purchasedPriceController.text,
      "selling_price": sellingPriceController.text,
      "estimated_selling_price": estimatedSellingPriceController.text,
      "date_of_purchase": dateOfPurchaseController.text,
      "is_local": isLocalController.text,
      "is_box": isBoxController.text,
      "is_second_hand": isSecondHandController.text,
      "accessories": accessoriesController.text,
      "descriptions": descriptionsController.text,
      "created_at": "2023-11-26T09:45:56.000000Z",
      "updated_at": "2023-11-26T09:45:56.000000Z",
      "product": {
        "name": nameController.text,
        "brand": brandController.text,
        "os": osController.text,
        "processor": processorController.text,
        "internal_memory": internalMemoryController.text,
        "screen_size": screenSizeController.text,
        "ram_memory": ramMemoryController.text,
        "back_camera": backCameraController.text,
        "front_camera": frontCameraController.text,
        "color": colorController.text,
        "battery": batteryController.text,
      },
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: json.encode(newProduct),
      );

      if (response.statusCode == 200) {
        print('Product created successfully');
      } else {
        print('HTTP Error: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }
}