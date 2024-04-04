import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:telefoncum/screens/add_product.dart';
import 'package:telefoncum/screens/edit_product.dart';
import 'package:telefoncum/screens/product_detail.dart';
import 'package:telefoncum/screens/totalEarning_screen.dart';

class ProductsFragment extends StatefulWidget {
  final String token;
  final String apiUrl;

  ProductsFragment({required this.token, required this.apiUrl});

  @override
  _ProductsFragmentState createState() => _ProductsFragmentState();
}

class _ProductsFragmentState extends State<ProductsFragment> {
  late List<Map<String, dynamic>> products;
  late List<Map<String, dynamic>> filteredProducts;
  late TextEditingController searchController;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    filteredProducts = [];
    products = []; // Initialize products list here
    _fetchProducts();
  }

  List<Map<String, dynamic>> get productsList => products;

  void _showProductDetail(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }

  Future<void> _deleteProduct(int productId) async {
    final url = Uri.parse('${widget.apiUrl}/api/product');

    try {
      final response = await http.delete(
        url.replace(queryParameters: {'product_id': '$productId'}),
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        await _fetchProducts();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ürün Başarıyla Silindi'),
          ),
        );
      } else {}
    } catch (error) {}
  }

  void _confirmDeleteProduct(int productId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Onayla'),
          content: Text('Silmek İstediğinizden emin misiniz?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('İptaş'),
            ),
            TextButton(
              onPressed: () {
                _deleteProduct(productId);
                Navigator.of(context).pop();
              },
              child: Text('Onayla'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchProducts() async {
    final url = Uri.parse('${widget.apiUrl}/product');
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

        if (responseData != null && responseData.containsKey('data')) {
          final List<dynamic> productsData = responseData['data'] ?? [];

          setState(() {
            products = List<Map<String, dynamic>>.from(productsData);
            filteredProducts = List<Map<String, dynamic>>.from(products);
          });
        }
      } else {}
    } catch (error) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ürünlerim'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchController,
              onChanged: _filterProducts,
              decoration: InputDecoration(
                labelText: 'Arama',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                return buildProductCard(filteredProducts[index]);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => NewProductFragment(
                      token: widget.token,
                      apiUrl: widget.apiUrl,
                    )),
          ).then((newProduct) {
            if (newProduct != null) {
              _updateProductList(newProduct);
            }
          });
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget buildProductCard(Map<String, dynamic> product) {
    int totalPurchasedPrice =
        int.tryParse(product['purchased_price'] ?? '0') ?? 0;
    int totalEstimatedSellingPrice =
        int.tryParse(product['estimated_selling_price'] ?? '0') ?? 0;
    int totalSellingPrice = int.tryParse(product['selling_price'] ?? '0') ?? 0;

    return Card(
      margin: EdgeInsets.all(8.0),
      elevation: 4.0,
      child: ListTile(
        title: Text(product['product']['name'] ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Toplam Harcanan Para: $totalPurchasedPrice'),
            Text('Beklenen Satış Geliri: $totalEstimatedSellingPrice'),
            Text('Gerçekleşen Satış Geliri: $totalSellingPrice'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.info),
              onPressed: () {
                _showProductDetail(product);
              },
            ),
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                _editProduct(product);
              },
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () {
                _confirmDeleteProduct(product['id']);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _editProduct(Map<String, dynamic> product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditScreen(
          apiUrl: widget.apiUrl,
          product: product,
          token: widget.token,
        ),
      ),
    ).then((editedProduct) {
      if (editedProduct != null) {
        _updateProductList(editedProduct);
      }
    });
  }

  void _updateProductList(Map<String, dynamic> updatedProduct) {
    setState(() {
      final index = products
          .indexWhere((product) => product['id'] == updatedProduct['id']);
      if (index != -1) {
        products[index] = updatedProduct;
      }
    });
  }

  void _filterProducts(String query) {
    setState(() {
      filteredProducts = products.where((product) {
        final String lowercaseQuery = query.toLowerCase();
        return product.values.any((value) {
          if (value is String) {
            return value.toLowerCase().contains(lowercaseQuery);
          } else if (value is Map<String, dynamic>) {
            return value.values.any((nestedValue) {
              return nestedValue is String &&
                  nestedValue.toLowerCase().contains(lowercaseQuery);
            });
          }
          return false;
        });
      }).toList();
    });
  }
}
