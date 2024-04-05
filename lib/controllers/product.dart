import 'dart:convert';

import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/services/product.dart';

class ProductController extends GetxController {
  
  final ProductService _productService = ProductService();
  static const _pageSize = 10;

  final PagingController<int, Product> pagingController =
      PagingController(firstPageKey: 1);

  int? firstPageKey;

  RxList<Product> products = <Product>[].obs;
  RxInt lastPage = 1.obs;

  @override
  void onInit() async {
    super.onInit();
    firstPageKey = pagingController.firstPageKey;
    pagingController.addPageRequestListener((pageKey) {
    print("products test");
      fetchProducts(pageKey);
    });
  }

  Future<void> fetchProducts(int pageKey) async {
    try {
      final List<Product> newItems = await _getItems(pageKey);

      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        pagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + 1;
        pagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print("Error fetching products: $error");
      pagingController.error = error;
    }
  }

  Future<List<Product>> _getItems(int pageKey) async {
    final response = await _productService.fetchProduct(pageKey);
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      if (responseData['success'] == 1) {
        List<Product> items = (responseData['data'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
            print("product $items");
        return items;
      } else {
        throw Exception(
            'Failed to load products. Response Code: ${response.statusCode}');
      }
    } else {
      throw Exception(
          'Failed to load products. Response Code: ${response.statusCode}');
    }
  }

  Future<void> refreshProducts() async {
    try {
      final List<Product> refreshedItems = await _getItems(1);
      pagingController.value =
          PagingState(nextPageKey: 2, itemList: refreshedItems);
      pagingController.itemList = refreshedItems;
      update();
    } catch (error) {
      print("Error refreshing products: $error");
    }
  }
}