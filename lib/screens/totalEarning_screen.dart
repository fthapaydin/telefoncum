import 'package:flutter/material.dart';

class TotalEarningsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> products;

  TotalEarningsScreen({required this.products});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Toplam Kazançlarım'),
      ),
      body: buildBody(context), // Metodu burada çağırıyoruz.
    );
  }

  Widget buildBody(BuildContext context) {
    int totalPurchasedPrice = 0;
    int totalEstimatedSellingPrice = 0;
    int totalSellingPrice = 0;

    for (var product in products) {
      totalPurchasedPrice += int.tryParse(product['purchased_price'] ?? '0') ?? 0;
      totalEstimatedSellingPrice += int.tryParse(product['estimated_selling_price'] ?? '0') ?? 0;
      totalSellingPrice += int.tryParse(product['selling_price'] ?? '0') ?? 0;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTotalPriceCard(
            title: 'Toplam Ürün Alım Fiyatı',
            price: totalPurchasedPrice,
            context: context,
            color: Colors.blue,
          ),
          SizedBox(height: 16.0),
          _buildTotalPriceCard(
            title: 'Toplam Beklenen Satış Fiyatı',
            price: totalEstimatedSellingPrice,
            context: context,
            color: Colors.green,
          ),
          SizedBox(height: 16.0),
          _buildTotalPriceCard(
            title: 'Toplam Gerçekleşen Satış Fiyatı',
            price: totalSellingPrice,
            context: context,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPriceCard({
    required String title,
    required int price,
    required BuildContext context,
    required Color color,
  }) {
    return Card(
      color: color,
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.0),
            Text(
              '$price₺',
              style: TextStyle(
                fontSize: 24.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
