import 'package:flutter/material.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  ProductDetailScreen({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Product Detail'),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildDataRow('ID', product['id'] ?? ''),
                  buildDivider(),
                  buildDataRow('Name', product['product']['name'] ?? ''),
                  buildDivider(),
                  buildDataRow('Brand', product['product']['brand'] ?? ''),
                  buildDivider(),
                  buildDataRow('OS', product['product']['os'] ?? ''),
                  buildDivider(),
                  buildDataRow('Processor', product['product']['processor'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Internal Memory', product['product']['internal_memory'] ?? ''),
                  buildDivider(),
                  buildDataRow('Color', product['product']['color'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Front Camera', product['product']['front_camera'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Back Camera', product['product']['back_camera'] ?? ''),
                  buildDivider(),
                  buildDataRow('Battery', product['product']['battery'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Screen Size', product['product']['screen_size'] ?? ''),
                  buildDivider(),
                  buildDataRow('Warranty', product['warranty'] ?? ''),
                  buildDivider(),
                  buildDataRow('Purchased Price', product['purchased_price'] ?? ''),
                  buildDivider(),
                  buildDataRow('Selling Price', product['selling_price'] ?? ''),
                  buildDivider(),
                  buildDataRow('Estimated Selling Price',
                      product['estimated_selling_price'] ?? ''),
                  buildDivider(),
                  buildDataRow('Accessories',
                      _getDisplayAccessories(product['accessories'])),
                  buildDivider(),
                  buildDataRow('Date of Purchase', product['date_of_purchase'] ?? ''),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDataRow(String label, dynamic value) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16.0,
        ),
      ),
      subtitle: Text(
        value.toString(),
        style: TextStyle(fontSize: 14.0),
      ),
    );
  }

  String _getDisplayAccessories(dynamic accessories) {
    if (accessories is List) {
      return accessories.join(', ');
    } else if (accessories is String) {
      return accessories;
    } else {
      return '';
    }
  }

  Widget buildDivider() {
    return Divider(
      thickness: 1.0,
      color: Colors.grey,
    );
  }
}
