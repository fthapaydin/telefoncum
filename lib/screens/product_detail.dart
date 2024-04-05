import 'package:flutter/material.dart';
import 'package:telefoncum/models/product.dart';

class ProductDetailScreen extends StatelessWidget {
  Product product;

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
               
                  buildDataRow('Ürün Adı', product.device.name ?? ''),
                  buildDivider(),
                  buildDataRow('Marka', product.device.brand ?? ''),
                  buildDivider(),
                  buildDataRow('İşlemci', product.device.os ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Hafıza', product.device.internalMemory ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Ön Kamera', product.device.frontCamera ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Arka Kamera', product.device.backCamera ?? ''),
                  buildDivider(),
                  buildDataRow('Batarya Özelliği', product.device.battery ?? ''),
                  buildDivider(),
                  buildDataRow(
                      'Ekran Boyutu', product.device.screenSize ?? ''),
                  buildDivider(),
                  buildDataRow('Garanti', product.warranty ?? ''),
                  buildDivider(),
                  buildDataRow('Alım Fiyatı', product.purchasedPrice ?? ''),
                  buildDivider(),
                  buildDataRow('Beklenen Satış Fiyatı',
                      product.estimatedSellingPrice ?? ''),
                  buildDivider(),
                  buildDataRow('Aksesuar',
                      _getDisplayAccessories(product.accessories)),
                  buildDivider(),
                  buildDataRow('Alım Tarihi', product.dateOfPurchase ?? ''),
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
