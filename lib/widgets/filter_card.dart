import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:telefoncum/controllers/product.dart';

class FilterCard extends StatelessWidget {
  final Function(double?, double?, String?, bool?) onApplyFilter;
  final _productController = Get.find<ProductController>();

  FilterCard({Key? key, required this.onApplyFilter}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController _minPriceController = TextEditingController();
    final TextEditingController _maxPriceController = TextEditingController();
    bool? _soldStatus;
    String? _selectedBrand;

    return Card(
      margin: const EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Products',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextField(
              controller: _minPriceController,
              decoration: InputDecoration(labelText: 'Minimum Price'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: _maxPriceController,
              decoration: const InputDecoration(labelText: 'Maximum Price'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              hint: const Text('Select Brand'),
              value: _selectedBrand,
              onChanged: (String? newValue) {
                _selectedBrand = newValue;
              },
              items: _productController.brands.map<DropdownMenuItem<String>>((brand) {
                return DropdownMenuItem<String>(
                  value: brand.name,
                  child: Text(brand.name),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            DropdownButton<bool>(
              hint: const Text('Sold Status'),
              value: _soldStatus,
              onChanged: (bool? newValue) {
                _soldStatus = newValue;
              },
              items: <bool>[true, false].map<DropdownMenuItem<bool>>((bool value) {
                return DropdownMenuItem<bool>(
                  value: value,
                  child: Text(value ? 'Sold' : 'Unsold'),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final minPrice = double.tryParse(_minPriceController.text);
                final maxPrice = double.tryParse(_maxPriceController.text);
                onApplyFilter(minPrice, maxPrice, _selectedBrand, _soldStatus);
              },
              child: const Text('Apply Filter'),
            ),
          ],
        ),
      ),
    );
  }
}
