import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/screens/product_edit.dart';
import 'package:telefoncum/widgets/custom_app_bar.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        backgroundColor: HexColor("#55a3e6"),
        title: product.device.name,
        canGoBack: true,
        textColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ürün Detayları',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.attach_money,
                'Ödenen Tutar',
                product.purchasedPrice,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.monetization_on,
                'Satış Fiyatı',
                product.sellingPrice,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.money_off,
                'Tahmini Satış Fiyatı',
                product.estimatedSellingPrice,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.calendar_today,
                'Satın Alma Tarihi',
                product.dateOfPurchase,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.check_box_outline_blank_outlined,
                'Kutu',
                product.checkBox == "1" ? "Var" : "Yok",
              ),
              const Divider(),
              _buildDetailRow(
                Icons.monitor_heart_outlined,
                'İkinci El',
                product.checkSecondHand == "1" ? "Evet" : "Hayır",
              ),
              const Divider(),
              _buildDetailRow(
                Icons.store_mall_directory_rounded,
                'Satış Durumu',
                product.checkSelled == "1" ? "Satıldı" : "Satılmadı",
              ),
              const Divider(),
              _buildDetailRow(
                Icons.headphones,
                'Aksesuar',
                product.accessories
              ),
              const Divider(),
              _buildDetailRow(
                Icons.description,
                'Açıklama',
                product.descriptions
              ),
              const SizedBox(height: 20),
              Text(
                'Cihaz Detayları',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.factory_rounded,
                'Marka',
                product.device.brand,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.phone_android,
                'İşletim Sistemi',
                product.device.os,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.memory,
                'İşlemci',
                product.device.processor,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.storage,
                'Hafıza',
                product.device.internalMemory,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.aspect_ratio,
                'Ekran Boyutu',
                product.device.screenSize,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.memory,
                'RAM',
                product.device.ramMemory,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.camera_rear,
                'Arka Kamera',
                product.device.backCamera,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.camera_front,
                'Ön Kamera',
                product.device.frontCamera,
              ),
              const Divider(),
              _buildDetailRow(
                Icons.battery_full,
                'Batarya',
                product.device.battery,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: SpeedDial(
        animatedIcon: AnimatedIcons.menu_close,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        overlayColor: Colors.black,
        overlayOpacity: 0.5,
        children: [
          SpeedDialChild(
            label: 'Düzenle',
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProductScreen(product: product),
                ),
              );
            },
            child: Icon(Icons.edit),
          ),
          SpeedDialChild(
            label: 'Satıldı Olarak İşaretle',
            backgroundColor: Colors.deepOrangeAccent,
            foregroundColor: Colors.white,
            onTap: () {
              // Düzenleme işlemi
            },
            child: Icon(Icons.check),
          ),
          SpeedDialChild(
            label: 'Sil',
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            onTap: () {
              // Silme işlemi
            },
            child: Icon(Icons.delete),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Text(
            "$title:",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontSize: 16),
              maxLines: 4,
            ),
          ),
        ],
      ),
    );
  }
}
