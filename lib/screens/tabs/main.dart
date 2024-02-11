import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:telefoncum/controllers/product.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/widgets/cards/product.dart';
import 'package:telefoncum/widgets/loading.dart';
import 'package:telefoncum/widgets/no_data.dart';

class MainTab extends StatelessWidget {
  MainTab({super.key});

  final ProductController _productController = Get.put(ProductController());

  ScrollController _scrollController = ScrollController();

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
