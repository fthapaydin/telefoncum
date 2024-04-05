import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/config.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/screens/add_product.dart';
import 'package:telefoncum/screens/edit_product.dart';
import 'package:telefoncum/screens/product_detail.dart';
import 'package:telefoncum/widgets/loading.dart';
import 'package:telefoncum/widgets/no_data.dart';
import 'package:telefoncum/widgets/product_card.dart';

class ProductsFragment extends StatefulWidget {
  @override
  _ProductsFragmentState createState() => _ProductsFragmentState();
}

class _ProductsFragmentState extends State<ProductsFragment> {
  late List<Map<String, dynamic>> products;
  late List<Map<String, dynamic>> filteredProducts;
  late TextEditingController searchController;
  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }


  // void _showProductDetail(Map<String, dynamic> product) {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (context) => ProductDetailScreen(product: product),
  //     ),
  //   );
  // }

  // Future<void> _deleteProduct(int productId) async {
  //   final url = Uri.parse('${ConfigConstant.baseUrl}/api/product');

  //   try {
  //     final response = await http.delete(
  //       url.replace(queryParameters: {'product_id': '$productId'}),
  //       headers: {
  //         'Authorization': 'Bearer ${authController.token}',
  //         'Accept': 'application/json',
  //         'Content-type': 'application/json',
  //       },
  //     );

  //     if (response.statusCode == 200) {
  //       await _fetchProducts();

  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Ürün Başarıyla Silindi'),
  //         ),
  //       );
  //     } else {}
  //   } catch (error) {}
  // }

  // void _confirmDeleteProduct(int productId) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         title: Text('Onayla'),
  //         content: Text('Silmek İstediğinizden emin misiniz?'),
  //         actions: <Widget>[
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop();
  //             },
  //             child: Text('İptaş'),
  //           ),
  //           TextButton(
  //             onPressed: () {
  //               _deleteProduct(productId);
  //               Navigator.of(context).pop();
  //             },
  //             child: Text('Onayla'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: HexColor("#212121"),
      onRefresh: () async {
        await _productController.refreshProducts();
      },
      child: PagedListView<int, Product>(
        scrollController: _scrollController,
        pagingController: _productController.pagingController,
        builderDelegate: PagedChildBuilderDelegate<Product>(
          itemBuilder: (context, item, index) => ProductCard(product: item),
          firstPageErrorIndicatorBuilder: (context) => NoDataFound(
            text: "Tekrar dene",
            onClick: () async {
              await _productController.refreshProducts();
            },
          ),
          noItemsFoundIndicatorBuilder: (context) => NoDataFound(
            text: "Gösterilecek cihaz listesi bulunamadı.",
            onClick: () async {
              await _productController.refreshProducts();
            },
          ),
          firstPageProgressIndicatorBuilder: (_) => const Loading(
            text: "Cihaz listesi yükleniyor...",
          ),
          newPageProgressIndicatorBuilder: (_) => const Loading(
            text: "",
          ),
        ),
      ),
    );
  }
}
