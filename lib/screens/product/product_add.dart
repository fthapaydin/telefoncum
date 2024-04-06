import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/constants/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/models/brand.dart';
import 'package:telefoncum/models/device.dart';
import 'package:telefoncum/widgets/app_bar.dart';

class ProductAddScreen extends StatefulWidget {
  const ProductAddScreen({super.key});

  @override
  _ProductAddScreenState createState() => _ProductAddScreenState();
}

class _ProductAddScreenState extends State<ProductAddScreen> {
  TextEditingController descriptionsController = TextEditingController();
  TextEditingController purchasedPriceController = TextEditingController();
  TextEditingController estimatedSellingPriceController =
      TextEditingController();
  TextEditingController accessoriesController = TextEditingController();
  TextEditingController warrantyController = TextEditingController();
  TextEditingController dateOfPurchaseController = TextEditingController();
  TextEditingController isLocalController = TextEditingController();
  TextEditingController isBoxController = TextEditingController();
  TextEditingController isSecondHandController = TextEditingController();

  List<Map<String, dynamic>> brands = [];
  List<Map<String, dynamic>> devices = [];
  Map<String, dynamic>? selectedBrand;
  Map<String, dynamic>? selectedDevice;
  DateTime? selectedDate;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());

  @override
  void initState() {
    super.initState();
    _productController.getBrands(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        title: "Cihaz Ekle",
        backgroundColor: ConfigConstant.primaryColor,
        canGoBack: true,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle("Cihaz Özellikleri"),
                _buildDivider(),
                const SizedBox(height: 8.0),
                _buildFieldTitle("Cihaz Marka"),
                Obx(() => _buildSelectModel()),
                const SizedBox(height: 8.0),
                _buildFieldTitle("Cihaz Model"),
                Obx(() => _buildSelectDevice()),
                const SizedBox(height: 16),
                _buildSectionTitle("Cihaz Durumu"),
                _buildDivider(),
                _buildTextField(purchasedPriceController, 'Satın Alım Fiyatı'),
                _buildTextField(
                    estimatedSellingPriceController, 'Tahmini Satış Fiyatı'),
                _buildTextField(descriptionsController, 'Açıklama'),
                _buildTextField(accessoriesController, 'Aksesuarlar'),
                _buildDateField(),
                _buildWarrantyCheckbox('Garanti süresi devam ediyor'),
                _buildCheckboxField(isBoxController, 'Orijinal kutusu var'),
                const SizedBox(height: 16.0),
                CheckboxListTile(
                  title: const Text('Yurt Dışı Cihazı'),
                  activeColor: ConfigConstant.primaryColor,
                  value: isLocalController.text == "1",
                  onChanged: (bool? value) {
                    setState(() {
                      isLocalController.text = value == true ? "1" : "0";
                    });
                  },
                ),
                CheckboxListTile(
                  title: Text('İkinci El'),
                  value: isSecondHandController.text == "1",
                  activeColor: ConfigConstant.primaryColor,
                  onChanged: (bool? value) {
                    setState(() {
                      isSecondHandController.text = value == true ? "1" : "0";
                    });
                  },
                ),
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
            _productController.createProduct(
              context: context,
              purchasedPrice: purchasedPriceController.text,
              estimatedSellingPrice: estimatedSellingPriceController.text,
              descriptions: descriptionsController.text,
              accessories: accessoriesController.text,
              dateOfPurchase: dateOfPurchaseController.text,
              warranty: warrantyController.text,
              isBox: isBoxController.text,
              isLocal: isLocalController.text,
              isSecondHand: isSecondHandController.text,
            );
          },
          child: Text(
            "Ekle",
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
        fontSize: 16.5,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      thickness: 1.0,
      color: Colors.grey,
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

  Widget _buildWarrantyCheckbox(String labelText) {
    bool hasWarranty = warrantyController.text == "var";

    return CheckboxListTile(
      title: Text(labelText),
      value: hasWarranty,
      activeColor: ConfigConstant.primaryColor,
      onChanged: (bool? value) {
        setState(() {
          hasWarranty = value!;
          warrantyController.text = hasWarranty ? "var" : "yok";
        });
      },
    );
  }

  Widget _buildSelectModel() {
    return Container(
      width: double.infinity,
      child: DropdownButton<String>(
        isExpanded: true,
        hint: const Text("Marka seçiniz..."),
        value: _productController.selectedBrand.value != null
            ? _productController.selectedBrand.value?.name
            : null,
        icon: const Icon(Icons.arrow_drop_down),
        iconSize: 24,
        elevation: 16,
        style: const TextStyle(fontSize: 16, color: Colors.black),
        onChanged: (String? value) {
          _productController.changeSelectedBrand(context, value!);
        },
        selectedItemBuilder: (BuildContext context) {
          return _productController.brands.map<Widget>((Brand brand) {
            return Container(
              alignment: Alignment.centerLeft,
              constraints: const BoxConstraints(minWidth: 100),
              child: Text(
                brand.name,
                style: TextStyle(
                  color: HexColor("#212121"),
                  fontWeight: FontWeight.normal,
                ),
              ),
            );
          }).toList();
        },
        items: _productController.brands.map((Brand brand) {
          return DropdownMenuItem(
            value: brand.name,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  brand.name,
                  style: TextStyle(
                    fontWeight: _productController.selectedBrand.value?.name ==
                            brand.name
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                _productController.selectedBrand.value?.name == brand.name
                    ? const Icon(
                        Icons.check,
                      )
                    : Text(brand.deviceCount)
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSelectDevice() {
    return Container(
      width: double.infinity,
      child: DropdownButton<String>(
        isExpanded: true,
        hint: const Text("Cihaz seçiniz..."),
        value: _productController.selectedDevice.value != null
            ? _productController.selectedDevice.value?.name
            : null,
        icon: const Icon(Icons.arrow_drop_down),
        iconSize: 24,
        elevation: 16,
        style: const TextStyle(fontSize: 16, color: Colors.black),
        onChanged: (String? value) {
          _productController.changeSelectedDevice(value!);
        },
        selectedItemBuilder: (BuildContext context) {
          return _productController.devices.map<Widget>((Device device) {
            return Container(
              alignment: Alignment.centerLeft,
              constraints: const BoxConstraints(minWidth: 100),
              child: Text(
                device.name,
                style: TextStyle(
                  color: HexColor("#212121"),
                  fontWeight: FontWeight.normal,
                ),
              ),
            );
          }).toList();
        },
        items: _productController.devices.map((Device device) {
          return DropdownMenuItem(
            value: device.name,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    device.name,
                    style: TextStyle(
                      fontWeight:
                          _productController.selectedDevice.value?.name ==
                                  device.name
                              ? FontWeight.bold
                              : FontWeight.normal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_productController.selectedDevice.value?.name ==
                    device.name)
                  const Icon(Icons.check)
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        onTap: () {
          _selectDate(context);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Alım Tarihi',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(5.0),
              borderSide: const BorderSide(
                color: Colors.blue,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                selectedDate != null
                    ? DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate!)
                    : 'Tarih Seçiniz',
              ),
              const Icon(Icons.calendar_today),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2025),
    );
    if (picked != null) {
      final TimeOfDay? selectedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (selectedTime != null) {
        setState(() {
          selectedDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            selectedTime.hour,
            selectedTime.minute,
          );
          dateOfPurchaseController.text =
              DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate!);
        });
      }
    }
  }
}
