import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/screens/product/product_detail.dart';
import 'package:telefoncum/screens/product/product_edit.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  ProductCard({Key? key, required this.product}) : super(key: key);

  final _productController = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: UniqueKey(),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (BuildContext context) {
              _productController.toggleSelledProduct(product);
            },
            backgroundColor: product.isSelled ? Colors.redAccent : Colors.green,
            foregroundColor: Colors.white,
            icon: product.isSelled ? Icons.remove_done : Icons.check,
            label: product.isSelled
                ? 'Satıldı işaretini kaldır'
                : 'Satıldı olarak işaretle',
          )
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            flex: 2,
            onPressed: (BuildContext context) {
              _productController.setSelectedPost(product.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProductEditScreen(),
                ),
              );
            },
            backgroundColor: HexColor("#FF0392CF"),
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: 'Düzenle',
          ),
          SlidableAction(
            onPressed: (BuildContext context) {
              _productController.deleteProduct(product: product);
            },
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
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.phone_iphone,
                    size: 19,
                  ),
                  Expanded(
                    child: Text(
                      product.device.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 17,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(
                    thickness: 0.5,
                    color: Colors.black,
                  ),
                  const SizedBox(height: 4),
                  Text('Açıklama: ${product.descriptions}'),
                  Text('Satın Alım Fiyatı: ${product.purchasedPrice}'),
                  Text(
                    'Satış Fiyatı: ${product.estimatedSellingPrice}',
                  ),
                  Text(
                    'Satın Alma Tarihi: ${product.dateOfPurchase}',
                  ),
                ],
              ),
              onTap: () {
                _productController.setSelectedPost(product.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProductDetailScreen(),
                  ),
                );
              },
            ),
            if (product.isSelled)
              Positioned(
                bottom: 0,
                right: 0,
                child: Visibility(
                  visible: true, // Burada gerekli koşulu ekleyebilirsiniz
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: const Size(50, 50),
                        painter: TrianglePainter(),
                      ),
                      const Positioned(
                        bottom: 0,
                        right: 0,
                        child: Icon(
                          Icons.check_outlined,
                          color: Colors.white,
                          size: 32.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
