import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductsFragment extends StatefulWidget {
  final String token;

  ProductsFragment({required this.token});

  @override
  _ProductsFragmentState createState() => _ProductsFragmentState();
}

class _ProductsFragmentState extends State<ProductsFragment> {
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    final url = Uri.parse('https://alikvkli.dev/api/product/list/');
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
        final Map<String, dynamic>? responseData = json.decode(response.body);

        if (responseData != null && responseData.containsKey('products')) {
          final List<dynamic> productsData = responseData['products'] ?? [];

          setState(() {
            products = List<Map<String, dynamic>>.from(productsData);
          });
        } else {
          // Handle null or unexpected response format
          print('Error: Unexpected response format');
        }
      } else {
        // Handle HTTP error
        print('HTTP Error: ${response.statusCode}');
      }
    } catch (error) {
      // Handle other errors
      print('Error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ürünlerim Fragment'),
      ),
      body: Center(
        child: ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              title: Text(product['name']),
              subtitle: Text('id: ${product['id']}'),
            );
          },
        ),
      ),
    );
  }
}
