import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewProductFragment extends StatefulWidget {
  final String token;
  final String apiUrl;

  NewProductFragment({
    required this.token,
    required this.apiUrl,
  });

  @override
  _NewProductFragmentState createState() => _NewProductFragmentState();
}

class _NewProductFragmentState extends State<NewProductFragment> {
  TextEditingController nameController = TextEditingController();
  TextEditingController brandController = TextEditingController();
  TextEditingController osController = TextEditingController();
  TextEditingController processorController = TextEditingController();
  TextEditingController internalMemoryController = TextEditingController();
  TextEditingController screenSizeController = TextEditingController();
  TextEditingController ramMemoryController = TextEditingController();
  TextEditingController backCameraController = TextEditingController();
  TextEditingController frontCameraController = TextEditingController();
  TextEditingController colorController = TextEditingController();
  TextEditingController batteryController = TextEditingController();
  TextEditingController warrantyController = TextEditingController();
  TextEditingController purchasedPriceController = TextEditingController();
  TextEditingController sellingPriceController = TextEditingController();
  TextEditingController estimatedSellingPriceController =
      TextEditingController();
  TextEditingController dateOfPurchaseController = TextEditingController();
  TextEditingController isLocalController = TextEditingController();
  TextEditingController isBoxController = TextEditingController();
  TextEditingController isSecondHandController = TextEditingController();
  TextEditingController isSelledController = TextEditingController();
  TextEditingController accessoriesController = TextEditingController();
  TextEditingController descriptionsController = TextEditingController();
  List<Map<String, dynamic>> brands = [];
  List<Map<String, dynamic>> devices = [];
  Map<String, dynamic>? selectedBrand;
  Map<String, dynamic>? selectedDevice;
  List<bool> isLocalToggleValues = [true, false];
  List<bool> conditionToggleValues = [true, false];
  @override
  void initState() {
    super.initState();
    _fetchBrands();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Yeni Ürün Ekle Fragment'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
           
              DropdownButtonFormField(
                value: selectedBrand,
                items: brands
                    .map((brand) => DropdownMenuItem(
                          value: brand,
                          child: Text(brand['name'] ?? ''),
                        ))
                    .toList(),
                onChanged: (value) async {
                  setState(() {
                    selectedBrand = value as Map<String, dynamic>?;
                  });

                  await _fetchDevices(selectedBrand?['id']);
                },
                decoration: InputDecoration(
                  labelText: 'Marka Seçimi',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16,),
              DropdownButtonFormField(
                value: selectedDevice,
                items: devices
                    .map((device) => DropdownMenuItem(
                          value: device,
                          child: Text(device['name'] ?? ''),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedDevice = value as Map<String, dynamic>?;
                    _updateFields(selectedDevice);
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Cihaz Seçiniz',
                  border: OutlineInputBorder(),
                ),
              ),
              _buildTextField(nameController, 'Cihaz Adı'),
              _buildTextField(osController, 'İşletim Sistemi'),
              _buildTextField(processorController, 'İşlemci'),
              _buildTextField(internalMemoryController, 'Hafıza'),
              _buildTextField(screenSizeController, 'Ekran Boyutu'),
              _buildTextField(ramMemoryController, 'Ram'),
              _buildTextField(backCameraController, 'Arka Kamera'),
              _buildTextField(frontCameraController, 'Ön Kamera'),
              _buildTextField(batteryController, 'Batarya Boyutu'),
              _buildTextField(descriptionsController, 'Açıklama'),
              _buildTextField(purchasedPriceController, 'Alım Fiyatı'),
              _buildTextField(
                  estimatedSellingPriceController, 'Tahmini Satış Fiyatı'),
                    _buildTextField(
                  accessoriesController, 'Aksesuarlar'),
              SizedBox(height: 16.0),
                 CheckboxListTile(
                title: Text('Türkiye Cihazı'),
                value: isLocalController.text == "1",
                onChanged: (bool? value) {
                  setState(() {
                    isLocalController.text = value == true ? "1" : "0";
                  });
                },
              ),
              CheckboxListTile(
                title: Text('Sıfır'),
                value: isSecondHandController.text == "1",
                onChanged: (bool? value) {
                  setState(() {
                    isSecondHandController.text = value == true ? "1" : "0";
                  });
                },
              ),
              ElevatedButton(
                onPressed: () {
                  _createNewProduct();
                },
                child: Text('Create Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String labelText) {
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

  Future<void> _fetchBrands() async {
    final url = Uri.parse('${widget.apiUrl}/config/brands');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<Map<String, dynamic>> brandList = List.from(data['data']);
        setState(() {
          brands = brandList;
        });
      } else {}
    } catch (error) {}
  }

  Future<void> _fetchDevices(int? brandId) async {
    if (brandId == null) return;

    final url = Uri.parse('${widget.apiUrl}/config/device?brand_id=$brandId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<Map<String, dynamic>> deviceList = List.from(data['data']);

        if (deviceList.isNotEmpty && deviceList[0].containsKey('brand')) {
          setState(() {
            devices = deviceList;
          });
        }
      }
    } catch (error) {}
  }

  void _updateFields(Map<String, dynamic>? selectedDevice) {
    if (selectedDevice == null) return;

    nameController.text = selectedDevice['name'] ?? '';
    osController.text = selectedDevice['os'] ?? '';
    processorController.text = selectedDevice['processor'] ?? '';
    internalMemoryController.text = selectedDevice['internal_memory'] ?? '';
    screenSizeController.text = selectedDevice['screen_size'] ?? '';
    ramMemoryController.text = selectedDevice['ram_memory'] ?? '';
    backCameraController.text = selectedDevice['back_camera'] ?? '';
    frontCameraController.text = selectedDevice['front_camera'] ?? '';
    colorController.text = selectedDevice['color'] ?? '';
    batteryController.text = selectedDevice['battery'] ?? '';
  }

  Future<void> _createNewProduct() async {
    final url = Uri.parse('${widget.apiUrl}/product');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: json.encode({
          'brand' : selectedBrand?['name'],
          'descriptions': descriptionsController.text,
          'name': nameController.text,
          'os': osController.text,
          'processor': processorController.text,
          'internal_memory': internalMemoryController.text,
          'screen_size': screenSizeController.text,
          'ram_memory': ramMemoryController.text,
          'back_camera': backCameraController.text,
          'front_camera': frontCameraController.text,
          'battery': batteryController.text,
          'is_local': isLocalController.text,
          'is_second_hand': isSecondHandController.text,
          'is_selled': isSelledController.text,
          'purchased_price': purchasedPriceController.text,
          'estimated_selling_price': estimatedSellingPriceController.text,
          'accessories' : accessoriesController.text,
        }),
      );

      if (response.statusCode == 200) {
      } else {}
    } catch (error) {}
  }
}
