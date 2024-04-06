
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

class ProductSoldScren extends StatefulWidget {
  const ProductSoldScren({super.key});

  @override
  _ProductSoldScrenState createState() => _ProductSoldScrenState();
}

class _ProductSoldScrenState extends State<ProductSoldScren> {
  final authController = Get.put(AuthController());
  final _productController = Get.put(ProductController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: HexColor("#212121"),
      onRefresh: () async {
        await _productController.refreshSoldProducts();
      },
      child: PagedListView<int, Product>(
        scrollController: _scrollController,
        pagingController: _productController.soldProductsPagingController,
        builderDelegate: PagedChildBuilderDelegate<Product>(
          itemBuilder: (context, item, index) => ProductCard(product: item),
          firstPageErrorIndicatorBuilder: (context) => NoDataFound(
            showTitle: true,
            text: "Tekrar dene",
            onClick: () async {
              await _productController.refreshSoldProducts();
            },
          ),
          noItemsFoundIndicatorBuilder: (context) => NoDataFound(
            showTitle: false,
            text: "Gösterilecek cihaz listesi bulunamadı.",
            onClick: () async {
              await _productController.refreshSoldProducts();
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
