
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
        scrollDirection: Axis.horizontal,
        child: FittedBox(
          fit: BoxFit.contain,
          child: DataTable(
            columns: [
              DataColumn(
                label: Text('Field'),
                numeric: false,
                tooltip: 'Product Field',
              ),
              DataColumn(
                label: Text('Value'),
                numeric: false,
                tooltip: 'Value',
              ),
            ],
            rows: [
              buildDataRow('ID', product['id'].toString()),
              buildDataRow('Name', product['product']['name']),
              buildDataRow('Brand', product['product']['brand']),
              buildDataRow('OS', product['product']['os']),
              buildDataRow('Processor', product['product']['processor']),
              buildDataRow('Internal Memory', product['product']['internal_memory']),
              buildDataRow('Color', product['product']['color']),
              buildDataRow('Front Camera', product['product']['front_camera']),
              buildDataRow('Back Camera', product['product']['back_camera']),
              buildDataRow('Battery', product['product']['battery']),
              buildDataRow('Screen Size', product['product']['screen_size']),
              buildDataRow('Warranty', product['warranty']),
              buildDataRow('Purchased Price', product['purchased_price']),
              buildDataRow('Selling Price', product['selling_price']),
              buildDataRow('Estimated Selling Price', product['estimated_selling_price']),
              buildDataRow('Accessories', _getDisplayAccessories(product['accessories'])),
              buildDataRow('Date of Purchase', product['date_of_purchase']),
            ],
          ),
        ),
      ),
    );
  }

  DataRow buildDataRow(String label, String value) {
    return DataRow(
      cells: [
        DataCell(
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16.0,
            ),
          ),
        ),
        DataCell(
          Text(
            value,
            style: TextStyle(fontSize: 14.0),
          ),
        ),
      ],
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
}