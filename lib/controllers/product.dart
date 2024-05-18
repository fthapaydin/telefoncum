import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/controllers/auth.dart';
import 'package:telefoncum/models/brand.dart';
import 'package:telefoncum/models/device.dart';
import 'package:telefoncum/models/product.dart';
import 'package:telefoncum/screens/home.dart';
import 'package:telefoncum/screens/product/product_detail.dart';
import 'package:telefoncum/services/product.dart';
import 'package:telefoncum/widgets/snackbar.dart';

class ProductController extends GetxController {
  final ProductService _productService = ProductService();
  static const _pageSize = 10;
  double? _minPrice;
  double? _maxPrice;

  final authController = Get.put(AuthController());

  final PagingController<int, Product> pagingController =
      PagingController(firstPageKey: 1);

  final PagingController<int, Product> soldProductsPagingController =
      PagingController(firstPageKey: 1);

  int? firstPageKey;

  Rx<Product?> selectedProduct = Rx<Product?>(null);

  RxList<Brand> brands = <Brand>[].obs;
  Rx<Brand?> selectedBrand = Rx<Brand?>(null);

  RxList<Device> devices = <Device>[].obs;
  Rx<Device?> selectedDevice = Rx<Device?>(null);

  RxInt lastPage = 1.obs;
  RxInt soldProductlastPage = 1.obs;

  @override
  void onInit() async {
    super.onInit();
    firstPageKey = pagingController.firstPageKey;
    pagingController.addPageRequestListener((pageKey) {
      fetchProducts(pageKey);
    });

    firstPageKey = soldProductsPagingController.firstPageKey;
    soldProductsPagingController.addPageRequestListener((pageKey) {
      fetchSoldProducts(pageKey);
    });
  }

  Future<void> changeSelectedBrand(BuildContext context, String value) async {
    Brand? find;
    try {
      find = brands.firstWhere((b) => b.name == value);
    } catch (e) {
      find = null;
    }
    selectedBrand.value = find;
    selectedDevice.value = null;
    await getDevices(context);
  }

  Future<void> changeSelectedDevice(String value) async {
    Device? find;
    try {
      find = devices.firstWhere((b) => b.name == value);
    } catch (e) {
      find = null;
    }
    selectedDevice.value = find;
    update();
  }

  Future<void> getDevices(BuildContext context) async {
    try {
      context.loaderOverlay.show();

      final response = await _productService.fetchDevices(
        brandId: selectedBrand.value!.id,
      );

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          List<Device> deviceList = (responseData['data'] as List)
              .map((item) => Device.fromJson(item))
              .toList();

          devices.assignAll(deviceList);
          update();
        } else {
          print("fetch devices exception1 : $response['message']");
          showCustomSnackBar(
            title: "Hata",
            message: "Teknik bir sorun oluştu!",
            isError: true,
          );
        }
      } else {
        print("fetch devices exception2 : ${response.statusCode}");
        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      showCustomSnackBar(
        title: "Hata",
        message: "Teknik bir sorun oluştu!",
        isError: true,
      );
      print("fetch devices exception3 : $error");
    } finally {
      context.loaderOverlay.hide();
    }
  }

  Future<void> getBrands(BuildContext context) async {
    try {
      context.loaderOverlay.show();
      final response = await _productService.fetchBrands();

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          List<Brand> brandList = (responseData['data'] as List)
              .map((item) => Brand.fromJson(item))
              .toList();

          brands.assignAll(brandList);
          update();
        } else {
          print("fetch brand exception1 : $response['message']");
          showCustomSnackBar(
            title: "Hata",
            message: "Teknik bir sorun oluştu!",
            isError: true,
          );
        }
      } else {
        print("fetch brand exception2 : ${response.statusCode}");
        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      showCustomSnackBar(
        title: "Hata",
        message: "Teknik bir sorun oluştu!",
        isError: true,
      );
      print("fetch brand exception3 : $error");
    } finally {
      context.loaderOverlay.hide();
    }
  }

  Future<void> createProduct({
    required BuildContext context,
    required String purchasedPrice,
    required String estimatedSellingPrice,
    required String descriptions,
    required String accessories,
    required String dateOfPurchase,
    required String warranty,
    required String isBox,
    required String isLocal,
    required String isSecondHand,
  }) async {
    if (warranty.isEmpty) {
      warranty = "yok";
    }

    if (isBox.isEmpty) {
      isBox = "0";
    }

    if (isLocal.isEmpty) {
      isLocal = "0";
    }

    if (isSecondHand.isEmpty) {
      isSecondHand = "0";
    }

    if (dateOfPurchase.isEmpty) {
      var now = DateTime.now();
      var formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
      String formattedTime = formatter.format(now);
      dateOfPurchase = formattedTime;
    }

    final Map<String, dynamic> data = {
      'brand_id': selectedBrand.value!.id,
      'model_id': selectedDevice.value!.id,
      'descriptions': descriptions,
      'is_local': isLocal == "1" ? "0" : "1",
      'is_second_hand': isSecondHand,
      'purchased_price': purchasedPrice,
      'estimated_selling_price': estimatedSellingPrice,
      'accessories': accessories,
      'warranty': warranty,
      'date_of_purchase': dateOfPurchase,
      'is_box': isBox,
    };

    String jsonData = jsonEncode(data);

    try {
      context.loaderOverlay.show();

      final response = await _productService.createProduct(jsonData);

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          Product productJson = Product.fromJson(responseData['data']);

          var currentList = List<Product>.from(pagingController.itemList!);
          currentList.insert(0, productJson);
          pagingController.itemList = currentList;
          selectedProduct.value = productJson;

          showCustomSnackBar(
              title: "Başarılı", message: "cihaz başarıyla eklendi");
          Get.to(ProductDetailScreen());
          update();
        } else {
          print("product add exception 1: ${responseData['message']}");
          showCustomSnackBar(
            title: "Hata",
            message: responseData['message'],
            isError: true,
          );
        }
      } else {
        print("product add exception 2: ${response.statusCode}");

        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (e) {
      print("product add exception 3: ${e.toString()}");
      showCustomSnackBar(
        title: "Hata",
        message: "Teknik bir sorun oluştu!",
        isError: true,
      );
    } finally {
      context.loaderOverlay.hide();
    }
  }

  void setSelectedPost(int productId) {
    Product? find;
    try {
      find = pagingController.itemList!.firstWhere((p) => p.id == productId);
    } catch (e) {
      find = null;
    }

    selectedProduct.value = find;
  }

  Future<void> toggleSelledProduct(Product product) async {
    final Map<String, dynamic> data = {
      "product_id": product.id,
      "warranty": product.warranty,
      "purchased_price": product.purchasedPrice,
      "estimated_selling_price": product.estimatedSellingPrice,
      "date_of_purchase": product.dateOfPurchase,
      "is_local": product.checkLocal,
      "is_box": product.checkBox,
      "is_second_hand": product.checkSecondHand,
      "is_selled": product.isSelled == true ? "0" : "1",
      "accessories": product.accessories,
      "descriptions": product.descriptions,
    };

    String jsonData = jsonEncode(data);

    try {
      final response = await _productService.updateProduct(jsonData: jsonData);

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          Product updatedProduct = Product.fromJson(responseData['data']);
          selectedProduct.value = updatedProduct;
          int index = pagingController.itemList!
              .indexWhere((p) => p.id == updatedProduct.id);
          if (index != -1) {
            pagingController.itemList![index] = updatedProduct;
            pagingController.itemList = List.from(pagingController.itemList!);
          }

          if (updatedProduct.isSelled) {
            int soldIndex = soldProductsPagingController.itemList
                    ?.indexWhere((p) => p.id == updatedProduct.id) ??
                -1;
            if (soldIndex != -1) {
              soldProductsPagingController.itemList![soldIndex] =
                  updatedProduct;
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              soldProductsPagingController.itemList?.insert(0, updatedProduct);
            }
          } else {
            int soldIndex = soldProductsPagingController.itemList
                    ?.indexWhere((p) => p.id == updatedProduct.id) ??
                -1;
            if (soldIndex != -1) {
              soldProductsPagingController.itemList!.removeAt(soldIndex);
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              print("No item found to remove.");
            }
          }

          showCustomSnackBar(
            title: "İşlem Başarılı",
            message: responseData['message'],
            isError: false,
          );

          update();
        } else {
          showCustomSnackBar(
            title: "Hata",
            message: responseData['message'],
            isError: true,
          );
        }
        // Navigator.pop(context, editedProduct);
      } else {
        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      print("product update exception: ${error}");
    }
  }

  Future<void> deleteProduct({bool? goBack, Product? product}) async {
    try {
      final Map<String, dynamic> data = {
        'product_id': product != null
            ? product.id.toString()
            : selectedProduct.value!.id.toString()
      };

      String jsonData = jsonEncode(data);

      final response = await _productService.deleteProduct(jsonData: jsonData);

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          if (product == null) {
            pagingController.itemList!
                .removeWhere((p) => p.id == selectedProduct.value!.id);
            pagingController.itemList = List.from(pagingController.itemList!);

            soldProductsPagingController.itemList!
                .removeWhere((p) => p.id == selectedProduct.value!.id);
            soldProductsPagingController.itemList =
                List.from(soldProductsPagingController.itemList!);
          } else {
            pagingController.itemList!.removeWhere((p) => p.id == product.id);
            pagingController.itemList = List.from(pagingController.itemList!);

            soldProductsPagingController.itemList!
                .removeWhere((p) => p.id == product.id);
            soldProductsPagingController.itemList =
                List.from(soldProductsPagingController.itemList!);
          }

          selectedProduct.value = null;
          showCustomSnackBar(
            title: "İşlem Başarılı",
            message: responseData['message'],
            isError: false,
          );

          if (goBack!) {
            Get.offAll(() => const HomeScreen());
          }
          update();
        } else {
          showCustomSnackBar(
            title: "Hata",
            message: responseData['message'],
            isError: true,
          );
        }
      } else {
        print("product delete exception: ${response.statusCode}");

        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      print("delete product exception: " + error.toString());
    }
  }

  Future<void> updateProduct({
    required String warranty,
    required String purchasedPrice,
    required String estimatedSellingPrice,
    required String dateOfPurchase,
    required String accessories,
    required String descriptions,
    required String isSelled,
    required String isLocal,
    required String isSecondHand,
    required String isBox,
  }) async {
    final Map<String, dynamic> data = {
      "product_id": selectedProduct.value!.id,
      "warranty": warranty,
      "purchased_price": purchasedPrice,
      "estimated_selling_price": estimatedSellingPrice,
      "date_of_purchase": dateOfPurchase,
      "is_local": isLocal,
      "is_box": isBox,
      "is_second_hand": isSecondHand,
      "is_selled": isSelled,
      "accessories": accessories,
      "descriptions": descriptions,
    };

    String jsonData = jsonEncode(data);

    try {
      final response = await _productService.updateProduct(jsonData: jsonData);

      if (response.statusCode == 200) {
        var responseData = json.decode(response.body);
        if (responseData['success'] == 1) {
          Product updatedProduct = Product.fromJson(responseData['data']);
          selectedProduct.value = updatedProduct;
          int index = pagingController.itemList!
              .indexWhere((p) => p.id == updatedProduct.id);
          if (index != -1) {
            pagingController.itemList![index] = updatedProduct;
            pagingController.itemList = List.from(pagingController.itemList!);
          }

          if (updatedProduct.isSelled) {
            int soldIndex = soldProductsPagingController.itemList
                    ?.indexWhere((p) => p.id == updatedProduct.id) ??
                -1;
            if (soldIndex != -1) {
              soldProductsPagingController.itemList![soldIndex] =
                  updatedProduct;
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              soldProductsPagingController.itemList?.insert(0, updatedProduct);
            }
          } else {
            int soldIndex = soldProductsPagingController.itemList
                    ?.indexWhere((p) => p.id == updatedProduct.id) ??
                -1;
            if (soldIndex != -1) {
              soldProductsPagingController.itemList!.removeAt(soldIndex);
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              print("No item found to remove.");
            }
          }

          showCustomSnackBar(
            title: "İşlem Başarılı",
            message: responseData['message'],
            isError: false,
          );

          update();
        } else {
          showCustomSnackBar(
            title: "Hata",
            message: responseData['message'],
            isError: true,
          );
        }
        // Navigator.pop(context, editedProduct);
      } else {
        showCustomSnackBar(
          title: "Hata",
          message: "Teknik bir sorun oluştu!",
          isError: true,
        );
      }
    } catch (error) {
      print("product update exception: ${error}");
    }
  }

  Future<void> fetchProducts(int pageKey) async {
    try {
      final List<Product> newItems = await _getItems(page: pageKey);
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

  Future<void> fetchSoldProducts(int pageKey) async {
    try {
      final List<Product> newItems =
          await _getItems(page: pageKey, isSelled: true);
      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        soldProductsPagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + 1;
        soldProductsPagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      print("Error sold fetching products: $error");
      soldProductsPagingController.error = error;
    }
  }

 Future<List<Product>> _getItems({required int page, bool? isSelled}) async {
    final response = await _productService.fetchProduct(page: page, isSelled: isSelled);
    if (response.statusCode == 200) {
      var responseData = json.decode(response.body);
      if (responseData['success'] == 1) {
        List<Product> items = (responseData['data'] as List)
            .map((item) => Product.fromJson(item))
            .where((item) {
          final minPrice = _minPrice ?? double.negativeInfinity;
          final maxPrice = _maxPrice ?? double.infinity;
          double purchasedPrice = double.tryParse(item.purchasedPrice) ?? 0.0;
          return purchasedPrice > minPrice && purchasedPrice <= maxPrice;
        }).toList();
        return items;
      }
    }
    return [];
  }

  Future<void> filterProducts(double? minPrice, double? maxPrice) async {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    await refreshProducts();
  }

  Future<void> refreshSoldProducts() async {
    try {
      final List<Product> refreshedItems =
          await _getItems(page: 1, isSelled: true);
      soldProductsPagingController.value =
          PagingState(nextPageKey: 2, itemList: refreshedItems);
      soldProductsPagingController.itemList = refreshedItems;
      update();
    } catch (error) {
      print("Error refreshing products: $error");
    }
  }

  Future<void> refreshProducts() async {
    try {
      final List<Product> refreshedItems = await _getItems(page: 1);
      pagingController.value =
          PagingState(nextPageKey: 2, itemList: refreshedItems);
      pagingController.itemList = refreshedItems;
      update();
    } catch (error) {
      print("Error refreshing products: $error");
    }
  }
}
