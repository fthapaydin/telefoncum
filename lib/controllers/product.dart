import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:telefoncum/constants/config.dart';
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
    final url = Uri.parse(
        '${ConfigConstant.baseUrl}/config/device?brand_id=${selectedBrand.value!.id}');

    try {
      context.loaderOverlay.show();

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${authController.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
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
    final url = Uri.parse('${ConfigConstant.baseUrl}/config/brands');

    try {
      context.loaderOverlay.show();
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer ${authController.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
      );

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

    print(jsonData);

    final url = Uri.parse('${ConfigConstant.baseUrl}/product');

    try {
      context.loaderOverlay.show();

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${authController.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: jsonData,
      );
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

  void toggleSelledProduct(bool value) {
    selectedProduct.value!.isSelled = !selectedProduct.value!.isSelled;
    print(selectedProduct.value!.isSelled);
    print("update selled");
    update();
  }

  Future<void> deleteProduct({bool? goBack, Product? product}) async {
    final url = Uri.parse('${ConfigConstant.baseUrl}/api/product');

    try {
      final Map<String, dynamic> data = {
        'product_id': product != null
            ? product.id.toString()
            : selectedProduct.value!.id.toString()
      };

      String jsonData = jsonEncode(data);

      final response =
          await http.delete(Uri.parse('${ConfigConstant.baseUrl}/product'),
              headers: {
                'Authorization': 'Bearer ${authController.token}',
                'Accept': 'application/json',
                'Content-type': 'application/json',
              },
              body: jsonData);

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
            Get.offAll(const HomeScreen());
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

  Future<void> updateProduct(
    String warranty,
    String purchasedPrice,
    String estimatedSellingPrice,
    String dateOfPurchase,
    String accessories,
    String descriptions,
  ) async {
    final Map<String, dynamic> data = {
      "product_id": selectedProduct.value!.id,
      "warranty": warranty,
      "purchased_price": purchasedPrice,
      "estimated_selling_price": estimatedSellingPrice,
      "date_of_purchase": dateOfPurchase,
      "is_local": "1",
      "is_box": "0",
      "is_second_hand": "1",
      "is_selled": selectedProduct.value!.isSelled == true ? 1 : 0,
      "accessories": accessories,
      "descriptions": descriptions,
    };

    String jsonData = jsonEncode(data);

    try {
      final response = await http.put(
        Uri.parse('${ConfigConstant.baseUrl}/product'),
        headers: {
          'Authorization': 'Bearer ${authController.token}',
          'Accept': 'application/json',
          'Content-type': 'application/json',
        },
        body: jsonData,
      );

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
          print("[isselled] ${updatedProduct.isSelled}");
          if (updatedProduct.isSelled) {
            int soldIndex = soldProductsPagingController.itemList!
                .indexWhere((p) => p.id == updatedProduct.id);
            if (soldIndex != -1) {
              soldProductsPagingController.itemList![index] = updatedProduct;
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              var currentList =
                  List<Product>.from(soldProductsPagingController.itemList!);
              currentList.insert(0, updatedProduct);
              soldProductsPagingController.itemList = currentList;
            }
          } else {
            print("ererer1");

            int soldIndex = soldProductsPagingController.itemList!
                .indexWhere((p) => p.id == updatedProduct.id);
            if (soldIndex != -1) {
              soldProductsPagingController.itemList!
                  .removeWhere((p) => p.id == updatedProduct.id);
              soldProductsPagingController.itemList =
                  List.from(soldProductsPagingController.itemList!);
            } else {
              print("ererer");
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

  Future<List<Product>> _getItems({
    required int page,
    bool? isSelled,
  }) async {
    final response =
        await _productService.fetchProduct(page: page, isSelled: isSelled);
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
