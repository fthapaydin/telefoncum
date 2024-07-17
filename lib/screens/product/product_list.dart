import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/widgets/loading.dart';
import 'package:telefoncum/widgets/no_data.dart';
import 'package:telefoncum/widgets/product_card.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());
  final ScrollController _scrollController = ScrollController();
  bool _isFilterCardVisible = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 16.0, bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Cihaz Listesi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black.withOpacity(0.7),
                    fontSize: 24.0,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _isFilterCardVisible ? Icons.filter_list_off : Icons.filter_list,
                    color: Colors.black.withOpacity(0.7),
                  ),
                  onPressed: () {
                    setState(() {
                      _isFilterCardVisible = !_isFilterCardVisible;
                    });
                  },
                ),
              ],
            ),
          ),
         /* if (_isFilterCardVisible)
            FilterCard(
              onApplyFilter: (minPrice, maxPrice, selectedBrand, soldStatus) {
                _productController.filterProducts(minPrice, maxPrice, selectedBrand, soldStatus);
              },
            ),
          
          */Expanded(
            child: RefreshIndicator(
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
                    showTitle: true,
                    text: "Tekrar dene",
                    onClick: () async {
                      await _productController.refreshProducts();
                    },
                  ),
                  noItemsFoundIndicatorBuilder: (context) => NoDataFound(
                    showTitle: false,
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
            ),
          ),
        ],
      ),
    );
  }
}
