import 'package:flutter/material.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;

  ProductDetailScreen({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ürün Detayıı'),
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
               
                  buildDataRow('Ürün Adı', product['product']['name'] ?? ''),
                  buildDivider(),
                  buildDataRow('Marka', product['product']['brand'] ?? ''),
                  buildDivider(),
                  buildDataRow('İşlemci', product['product']['os'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Hafıza', product['product']['internal_memory'] ?? ''),
                  buildDivider(),
                  buildDataRow('Renk', product['product']['color'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Ön Kamera', product['product']['front_camera'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Arka Kamera', product['product']['back_camera'] ?? ''),
                  buildDivider(),
                  buildDataRow('Batarya Özelliği', product['product']['battery'] ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Ekran Boyutu', product['product']['screen_size'] ?? ''),
                  buildDivider(),
                  buildDataRow('Garanti', product['warranty'] ?? ''),
                  buildDivider(),
                  buildDataRow('Alım Fiyatı', product['purchased_price'] ?? ''),
                  buildDivider(),
                  buildDataRow('Beklenen Satış Fiyatı',
                      product['estimated_selling_price'] ?? ''),
                  buildDivider(),
                  buildDataRow('Aksesuar',
                      _getDisplayAccessories(product['accessories'])),
                  buildDivider(),
                  buildDataRow('Alım Tarihi', product['date_of_purchase'] ?? ''),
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
