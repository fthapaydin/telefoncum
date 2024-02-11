import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/screens/product_detail.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  ProductCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: UniqueKey(),
      endActionPane:  ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            flex: 2,
            onPressed: doNothing,
            backgroundColor: HexColor("#FF0392CF"),
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Düzenle',
          ),
          const SlidableAction(
            onPressed: doNothing,
            backgroundColor: Colors.redAccent,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Sil',
          ),
        ],
      ),
      child: Card(
        elevation: 4,
        color: HexColor("#ffffff"),
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          title: Text(
            product.device.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'Ödenen Tutar: ${product.purchasedPrice}',
                style: TextStyle(color: Colors.grey[700]),
              ),
              Text(
                'Satış Fiyatı: ${product.sellingPrice}',
                style: TextStyle(color: Colors.grey[700]),
              ),
              Text(
                'Tahmini Satış Fiyatı: ${product.estimatedSellingPrice}',
                style: TextStyle(color: Colors.grey[700]),
              ),
              Text(
                'Satın alma tarihi: ${product.dateOfPurchase}',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
          onTap: () {
            Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>  ProductDetailScreen(product: product,),
                  ),
                );
          },
        ),
      ),
    );
  }
}

void doNothing(BuildContext context) {}
