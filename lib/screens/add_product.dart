import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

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
  TextEditingController descriptionsController = TextEditingController();
  TextEditingController purchasedPriceController = TextEditingController();
  TextEditingController estimatedSellingPriceController =
      TextEditingController();
  TextEditingController accessoriesController = TextEditingController();
  TextEditingController warrantyController = TextEditingController();
  TextEditingController sellingPriceController = TextEditingController();
  TextEditingController dateOfPurchaseController = TextEditingController();
  TextEditingController isLocalController = TextEditingController();
  TextEditingController isBoxController = TextEditingController();
  TextEditingController isSecondHandController = TextEditingController();
  TextEditingController isSelledController = TextEditingController();

  List<Map<String, dynamic>> brands = [];
  List<Map<String, dynamic>> devices = [];
  Map<String, dynamic>? selectedBrand;
  Map<String, dynamic>? selectedDevice;
  DateTime? selectedDate;

  GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchBrands();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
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
                    selectedDevice = null;
                  });

                  await _fetchDevices(selectedBrand?['id']);
                },
                decoration: InputDecoration(
                  labelText: 'Marka Seçimi',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(
                height: 16,
              ),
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
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Cihaz Seçiniz',
                  border: OutlineInputBorder(),
                ),
              ),
              _buildTextField(descriptionsController, 'Açıklama'),
              _buildTextField(purchasedPriceController, 'Alım Fiyatı'),
              _buildTextField(
                  estimatedSellingPriceController, 'Tahmini Satış Fiyatı'),
              _buildTextField(accessoriesController, 'Aksesuarlar'),
             _buildTextField(sellingPriceController, 'Satış Fiyatı'),
              _buildDateField(),
              _buildWarrantyCheckbox('Garanti Süresi Var mı?'),
              _buildCheckboxField(isBoxController, 'Kutulu mu?'),
              _buildCheckboxField(isSelledController, 'Satıldı mı?'),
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
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _createNewProduct();
        },
        child: Icon(Icons.add),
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

  Widget _buildCheckboxField(
      TextEditingController controller, String labelText) {
    return CheckboxListTile(
      title: Text(labelText),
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
      onChanged: (bool? value) {
        setState(() {
          hasWarranty = value!;
          warrantyController.text = hasWarranty ? "var" : "yok";
        });
      },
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
            border: OutlineInputBorder(),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                selectedDate != null
                    ? DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate!)
                    : 'Tarih Seçiniz',
              ),
              Icon(Icons.calendar_today),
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

  Future<void> _createNewProduct() async {
    final url = Uri.parse('${widget.apiUrl}/product');

    try {
      String purchasedPrice = purchasedPriceController.text;
      String estimatedSellingPrice = estimatedSellingPriceController.text;
       String sellingPrice = sellingPriceController.text;
      String warranty = warrantyController.text;
      String isBox = isBoxController.text;
      String isLocal = isLocalController.text;
      String isSecondHand = isSecondHandController.text;
      String isSelled = isSelledController.text;

      if (isSelled.isEmpty) {
        isSelled = "0";
      }
       if (warranty.isEmpty) {
        warranty = "yok";
      }
      if (isLocal.isEmpty) {
        isLocal = "0";
      }
      if (isSecondHand.isEmpty) {
        isSecondHand = "0";
      }
      if (isBox.isEmpty) {
        isBox = "0";
      }

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: json.encode({
          'brand_id': selectedBrand?['id'],
          'model_id': selectedDevice?['id'],
          'descriptions': descriptionsController.text,
          'is_local': isLocal,
          'is_second_hand': isSecondHand,
          'is_selled': isSelled,
          'purchased_price': purchasedPrice,
          'estimated_selling_price': estimatedSellingPrice,
          'accessories': accessoriesController.text,
          'warranty': warranty,
          'selling_price': sellingPrice,
          'date_of_purchase': dateOfPurchaseController.text,
          'is_box': isBox,
        }),
      );
      if (response.statusCode == 200) {
      Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('Ürün başarıyla oluşturuldu'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {}
    } catch (e) {}
  }
}
