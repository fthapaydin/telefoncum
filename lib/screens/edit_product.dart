import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';


class ProductEditScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final String token;
  final String apiUrl;

  ProductEditScreen({required this.product, required this.token, required this.apiUrl});

  @override
  _ProductEditScreenState createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  late TextEditingController nameController;
  late TextEditingController internalMemoryController;
  late TextEditingController colorController;
  late TextEditingController batteryController;
  late TextEditingController screenSizeController;
  late TextEditingController purchasedPriceController;
  late TextEditingController estimatedSellingPriceController;
  late TextEditingController warrantyController;
  late TextEditingController sellingPriceController;
  late TextEditingController dateOfPurchaseController;
  late TextEditingController accessoriesController;
  late TextEditingController descriptionsController;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.product['product']['name']);
    internalMemoryController = TextEditingController(text: widget.product['product']['internal_memory']);
    colorController = TextEditingController(text: widget.product['product']['color']);
    batteryController = TextEditingController(text: widget.product['product']['battery']);
    screenSizeController = TextEditingController(text: widget.product['product']['screen_size']);
    purchasedPriceController = TextEditingController(text: widget.product['purchased_price']);
    estimatedSellingPriceController = TextEditingController(text: widget.product['estimated_selling_price']);
    warrantyController = TextEditingController(text: widget.product['warranty']);
    sellingPriceController = TextEditingController(text: widget.product['selling_price']);
    dateOfPurchaseController = TextEditingController(text: widget.product['date_of_purchase']);
    accessoriesController = TextEditingController(text: widget.product['accessories']);
    descriptionsController = TextEditingController(text: widget.product['descriptions']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('edit_product'.tr),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildDetailRow('Name', nameController),
              buildDetailRow('Internal Memory', internalMemoryController),
              buildDetailRow('Color', colorController),
              buildDetailRow('Battery', batteryController),
              buildDetailRow('Screen Size', screenSizeController),
              buildDetailRow('Purchased Price', purchasedPriceController),
              buildDetailRow('Estimated Selling Price', estimatedSellingPriceController),
              buildDetailRow('Warranty', warrantyController),
              buildDetailRow('Selling Price', sellingPriceController),
              buildDetailRow('Date of Purchase', dateOfPurchaseController),
              buildDetailRow('Accessories', accessoriesController),
              buildDetailRow('Descriptions', descriptionsController),

              SizedBox(height: 16.0),

              ElevatedButton(
                onPressed: () {
                  _editProduct();
                },
                child: Text('Edit Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDetailRow(String label, TextEditingController controller) {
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
     "product_id": widget.product['id'],
      "warranty": warrantyController.text,
      "purchased_price": purchasedPriceController.text,
      "selling_price": sellingPriceController.text,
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
        Uri.parse('http://127.0.0.1:8000'),
        headers: {
           'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',

        },
        body: jsonEncode(editedProduct),
      );

      if (response.statusCode == 200) {
        Navigator.pop(context, editedProduct);
      } else {
        
      }
    } catch (error) {
    }
  }
}