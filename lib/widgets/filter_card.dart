import 'package:flutter/material.dart';

class FilterCard extends StatelessWidget {
  final Function(double?, double?, String?, String?) onApplyFilter;

  const FilterCard({Key? key, required this.onApplyFilter}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController _minPriceController = TextEditingController();
    final TextEditingController _maxPriceController = TextEditingController();
    final TextEditingController _brandController = TextEditingController();
    String? _selectedStatus;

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
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Status'),
              value: _selectedStatus,
              items: [
                DropdownMenuItem(value: null, child: Text('Any')),
                DropdownMenuItem(value: 'sold', child: Text('Sold')),
                DropdownMenuItem(value: 'available', child: Text('Available')),
              ],
              onChanged: (value) {
                _selectedStatus = value;
              },
            ),
            TextField(
              controller: _brandController,
              decoration: InputDecoration(labelText: 'Brand'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final minPrice = double.tryParse(_minPriceController.text);
                final maxPrice = double.tryParse(_maxPriceController.text);
                onApplyFilter(minPrice, maxPrice, _selectedStatus, _brandController.text);
              },
              child: const Text('Apply Filter'),
            ),
          ],
        ),
      ),
    );
  }
}
