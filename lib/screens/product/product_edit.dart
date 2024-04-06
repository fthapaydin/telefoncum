import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:loader_overlay/loader_overlay.dart';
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
  late TextEditingController selledController;
  late TextEditingController isLocalController;
  late TextEditingController isSecondHandController;
  late TextEditingController isBoxController;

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
    selledController = TextEditingController(
        text: _productController.selectedProduct.value!.isSelled ? "1" : "0");
    isLocalController = TextEditingController(
        text: _productController.selectedProduct.value!.checkLocal);
    isSecondHandController = TextEditingController(
        text: _productController.selectedProduct.value!.checkSecondHand);
    isBoxController = TextEditingController(
        text: _productController.selectedProduct.value!.checkBox);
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
      body: LoaderOverlay(
        useDefaultLoading: false,
        overlayWidgetBuilder: (_) {
          return Center(
            child: SpinKitRing(
              color: HexColor("#212121"),
              lineWidth: 4.0,
            ),
          );
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildFieldTitle("Cihaz Marka"),
                        Text(_productController
                            .selectedProduct.value!.device.brand),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildFieldTitle("Cihaz Model"),
                        Text(_productController
                            .selectedProduct.value!.device.name),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 16.0),
                _buildTextField(purchasedPriceController, 'Satın alım fiyatı'),
                _buildTextField(
                    estimatedSellingPriceController, 'Tahmini satış fiyatı'),
                _buildTextField(accessoriesController, 'Aksesuarlar'),
                _buildTextField(descriptionsController, 'Açıklama'),
                _buildCheckboxField(selledController, "Cihaz Satıldı"),
                _buildCheckboxField(isSecondHandController, "İkinci El"),
                _buildCheckboxField(isBoxController, "Orijinal kutusu var"),
                _buildCheckboxField(isLocalController, "Yurt Dışı Cihazı"),
              ],
            ),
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
              warranty: warrantyController.text,
              purchasedPrice: purchasedPriceController.text,
              estimatedSellingPrice: estimatedSellingPriceController.text,
              dateOfPurchase: dateOfPurchaseController.text,
              accessories: accessoriesController.text,
              isSelled: selledController.text,
              isLocal: isLocalController.text,
              isSecondHand: isSecondHandController.text,
              isBox: isBoxController.text,
              descriptions: descriptionsController.text,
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

  Widget _buildFieldTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildCheckboxField(
      TextEditingController controller, String labelText) {
    return CheckboxListTile(
      title: Text(labelText),
      activeColor: ConfigConstant.primaryColor,
      value: controller.text == "1",
      onChanged: (bool? value) {
        setState(() {
          controller.text = value == true ? "1" : "0";
        });
      },
    );
  }

  Widget _buildDivider() {
    return const Divider(
      thickness: 1.0,
      color: Colors.grey,
    );
  }

  Widget _buildTextField(TextEditingController controller, String labelText) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          fontSize: 16.0, // Yazı boyutu
          color: Colors.black, // Yazı rengi
        ),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: TextStyle(
            fontSize: 16.0, // Etiket yazı boyutu
            color: Colors.grey[700], // Etiket yazı rengi
          ),
          filled: true,
          fillColor: Colors.white, // Dolgu rengi
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0), // Kenar yarıçapı
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0), // Kenar yarıçapı
            borderSide:
                BorderSide(color: Colors.blue), // Aktif durum kenar rengi
          ),
        ),
      ),
    );
  }
}
