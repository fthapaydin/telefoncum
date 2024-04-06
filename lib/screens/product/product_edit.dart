import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/widgets/app_bar.dart';

class ProductEditScreen extends StatefulWidget {
  const ProductEditScreen({super.key});

  @override
  _ProductEditScreenState createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  late TextEditingController nameController;
  late TextEditingController internalMemoryController;
  late TextEditingController batteryController;
  late TextEditingController screenSizeController;
  late TextEditingController purchasedPriceController;
  late TextEditingController estimatedSellingPriceController;
  late TextEditingController warrantyController;
  late TextEditingController sellingPriceController;
  late TextEditingController dateOfPurchaseController;
  late TextEditingController accessoriesController;
  late TextEditingController descriptionsController;

  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: _productController.selectedProduct.value!.device.name,
    );
    internalMemoryController = TextEditingController(
        text: _productController.selectedProduct.value!.device.internalMemory);
    batteryController = TextEditingController(
        text: _productController.selectedProduct.value!.device.battery);
    screenSizeController = TextEditingController(
        text: _productController.selectedProduct.value!.device.screenSize);
    purchasedPriceController = TextEditingController(
        text: _productController.selectedProduct.value!.purchasedPrice);
    estimatedSellingPriceController = TextEditingController(
        text: _productController.selectedProduct.value!.estimatedSellingPrice);
    warrantyController = TextEditingController(
        text: _productController.selectedProduct.value!.warranty);
    dateOfPurchaseController = TextEditingController(
        text: _productController.selectedProduct.value!.dateOfPurchase);
    accessoriesController = TextEditingController(
        text: _productController.selectedProduct.value!.accessories);
    descriptionsController = TextEditingController(
        text: _productController.selectedProduct.value!.descriptions);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Cihaz Düzenle",
        backgroundColor: ConfigConstant.primaryColor,
        canGoBack: true,
        actionButton: Row(
          children: [
            IconButton(
              onPressed: () {
                _productController.deleteProduct(goBack: true);
              },
              icon: const Icon(Icons.delete),
              color: Colors.white,
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildDetailRow('Ürün Adı', nameController, true),
              buildDetailRow('Dahili Hafıza', internalMemoryController, true),
              buildDetailRow('Batarya', batteryController, true),
              buildDetailRow('Ekran Boyutu', screenSizeController, true),
              buildDetailRow('Alım Fiyatı', purchasedPriceController, false),
              buildDetailRow('Tahmini Satış Fiyatı',
                  estimatedSellingPriceController, false),
              buildDetailRow('Garanti Durumu', warrantyController, false),
              buildDetailRow('Aksesuarlar', accessoriesController, false),
              buildDetailRow('Açıklamalar', descriptionsController, false),
              Row(
                children: [
                  Obx(
                    () => Checkbox(
                      value: _productController.selectedProduct.value!.isSelled,
                      activeColor: Colors.green,
                      checkColor: Colors.white,
                      visualDensity: const VisualDensity(
                        horizontal: -4.0,
                        vertical: -4.0,
                      ),
                      onChanged: (value) {
                        _productController.toggleSelledProduct(value!);
                        // _productController.toggleSelledProduct(
                        //     _productController.selectedProduct.value!.id, value!);
                      },
                    ),
                  ),
                  Text(
                    'Satıldı',
                    style: TextStyle(
                      fontSize: 16.0,
                      color: HexColor("#212121"),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border(
            top: BorderSide(
              color: Colors.grey.withOpacity(0.5),
              width: 0.5,
            ),
          ),
        ),
        child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: MaterialStateColor.resolveWith(
              (states) {
                return Colors.green;
              },
            ),
          ),
          onPressed: () {
            _productController.updateProduct(
              warrantyController.text,
              purchasedPriceController.text,
              estimatedSellingPriceController.text,
              dateOfPurchaseController.text,
              accessoriesController.text,
              descriptionsController.text,
            );
          },
          child: Text(
            "Kaydet",
            style: TextStyle(
              color: HexColor("#ffffff"),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildDetailRow(
      String label, TextEditingController controller, bool isReadOnly) {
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
              readOnly: isReadOnly,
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
}
