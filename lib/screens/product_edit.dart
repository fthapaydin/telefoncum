import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/widgets/custom_app_bar.dart';

class EditProductScreen extends StatefulWidget {
  final Product product;

  const EditProductScreen({Key? key, required this.product}) : super(key: key);

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController _purchasedPriceController;
  late TextEditingController _sellingPriceController;
  // Diğer alanlar için de gerekli TextEditingController'leri ekleyin

  @override
  void initState() {
    super.initState();
    _purchasedPriceController =
        TextEditingController(text: widget.product.purchasedPrice);
    _sellingPriceController =
        TextEditingController(text: widget.product.sellingPrice);
    // Diğer alanlar için de gerekli TextEditingController'leri başlatın
  }

  @override
  void dispose() {
    _purchasedPriceController.dispose();
    _sellingPriceController.dispose();
    // Diğer TextEditingController'leri de dispose edin
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        backgroundColor: HexColor("#55a3e6"),
        title: widget.product.device.name,
        canGoBack: true,
        textColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ürün Detayları',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            _buildTextField('Ödenen Tutar', _purchasedPriceController),
            _buildTextField('Satış Fiyatı', _sellingPriceController),
            // Diğer alanlar için de gerekli _buildTextField metodunu çağırın
            SizedBox(height: 20),
            Text(
              'Cihaz Detayları',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Cihaz detayları için gerekli alanları ekleyin
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Güncelleme işlemini gerçekleştirin
                // _purchasedPriceController.text, _sellingPriceController.text gibi controller'ları kullanarak değerlere erişebilirsiniz
              },
              child: Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String labelText, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: labelText,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
