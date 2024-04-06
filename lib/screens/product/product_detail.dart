import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/screens/product/product_edit.dart';
import 'package:telefoncum/widgets/app_bar.dart';

class ProductDetailScreen extends StatelessWidget {
  ProductDetailScreen({super.key});

  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Cihaz Detayı",
        backgroundColor: ConfigConstant.primaryColor,
        canGoBack: true,
        actionButton: Row(
          children: [
            IconButton(
              onPressed: () {
                _productController.setSelectedPost(
                  _productController.selectedProduct.value!.id,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProductEditScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
              color: Colors.white,
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle("Cihaz Durumu"),
              _buildModelDetails(),
              buildDivider(),
              _buildSectionTitle("Cihaz Özellikleri"),
              buildDivider(),
              _buildPhoneDetails(),
              buildDivider(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20.0,
        ),
      ),
    );
  }

  Widget _buildModelDetails() {
    return Column(
      children: [
        Obx(
          () => _buildDataRow(
              'Model', _productController.selectedProduct.value!.device.name),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Alım Fiyatı',
              _productController.selectedProduct.value!.purchasedPrice),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Beklenen Satış Fiyatı',
              _productController.selectedProduct.value!.estimatedSellingPrice),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow(
              'Garanti', _productController.selectedProduct.value!.warranty),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow(
            'Kutu',
            _productController.selectedProduct.value!.checkBox == "0"
                ? "Yok"
                : "Var",
          ),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow(
            'Yurt Dışı Cihazı',
            _productController.selectedProduct.value!.checkLocal == "1"
                ? "Hayır"
                : "Evet",
          ),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow(
            'İkinci El Cihaz',
            _productController.selectedProduct.value!.checkSecondHand == "1"
                ? "Evet"
                : "Hayır",
          ),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow(
            'Aksesuar',
            _getDisplayAccessories(
                _productController.selectedProduct.value!.accessories),
          ),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Alım Tarihi',
              _productController.selectedProduct.value!.dateOfPurchase),
        ),
      ],
    );
  }

  Widget _buildPhoneDetails() {
    return Column(
      children: [
        Obx(
          () => _buildDataRow(
              'Marka', _productController.selectedProduct.value!.device.brand),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('İşletim Sistemi',
              _productController.selectedProduct.value!.device.os),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('İşlemci',
              _productController.selectedProduct.value!.device.processor),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Hafıza',
              _productController.selectedProduct.value!.device.internalMemory),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Ram',
              _productController.selectedProduct.value!.device.ramMemory),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Ön Kamera',
              _productController.selectedProduct.value!.device.frontCamera),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Arka Kamera',
              _productController.selectedProduct.value!.device.backCamera),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Batarya Özelliği',
              _productController.selectedProduct.value!.device.battery),
        ),
        buildDivider(),
        Obx(
          () => _buildDataRow('Ekran Boyutu',
              _productController.selectedProduct.value!.device.screenSize),
        ),
      ],
    );
  }

  Widget _buildDataRow(String label, dynamic value) {
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16.0,
        ),
      ),
      subtitle: Text(
        value.toString(),
        style: const TextStyle(fontSize: 14.0),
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
    return const Divider(
      thickness: 1.0,
      color: Colors.grey,
    );
  }
}
