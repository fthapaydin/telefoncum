import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:telefoncum/controllers/auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> filteredProducts = [];
  final authController = Get.put(AuthController());

  @override
  void initState() {
    super.initState();
    authController.getStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: const Text(
                      'Bilgilerim',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_pin,
                              size: 18.0,
                            ),
                            const SizedBox(width: 8.0),
                            Obx(
                              () => Text(
                                "Kullanıcı adı : @${authController.user.value?.username}",
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.email,
                              size: 16.0,
                            ),
                            const SizedBox(width: 8.0),
                            Obx(
                              () => Text(
                                'E-mail: ${authController.user.value?.email}',
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.phone,
                              size: 16.0,
                            ),
                            const SizedBox(width: 8.0),
                            Obx(
                              () => Text(
                                  "Telefon: ${authController.user.value?.telephone}"),
                            )
                          ],
                        ),
                        const Divider(),
                        Obx(
                          () => Row(
                            children: [
                              const Icon(
                                Icons.info,
                                size: 16.0,
                              ),
                              const SizedBox(width: 8.0),
                              Text(
                                  "Toplam Cihaz Sayısı: ${authController.totalDevice}"),
                            ],
                          ),
                        ),
                        Obx(
                          () => Row(
                            children: [
                              const Icon(
                                Icons.info,
                                size: 16.0,
                              ),
                              const SizedBox(width: 8.0),
                              Text(
                                  "Toplam Satılan Cihaz Sayısı: ${authController.totalSoldDevice}")
                            ],
                          ),
                        ),
                        Obx(
                          () => Row(
                            children: [
                              const Icon(
                                Icons.info,
                                size: 16.0,
                              ),
                              const SizedBox(width: 8.0),
                              Text(
                                  "Satışı Bekleyen Cihaz Sayısı: ${authController.totalWaitingDevice}")
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  const Divider(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Obx(
                        () => _buildTotalPriceCard(
                          title:
                              'Toplam Satışı Gerçekleşen Cihazlardan Kazanılan Ücret',
                          price: authController.totalSoldEstimatedEarning.value,
                          context: context,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      Obx(
                        () => _buildTotalPriceCard(
                          title: 'Cihazlara Ödenen Ücret',
                          price: authController.totalPurchased.value,
                          context: context,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      Obx(
                        () => _buildTotalPriceCard(
                          title: 'Satış Beklenen Cihazlardan Kazanılacak Ücret',
                          price: authController.totalEstimatedEarning.value,
                          context: context,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
            // TotalEarningsScreen(products: products).buildBody(context),
          ],
        ),
      ),
    );
  }

  String formatCurrency(var price) {
    final formatter = NumberFormat("#,##0.00", "tr_TR");
    return '${formatter.format(price)} TL';
  }

  Widget _buildTotalPriceCard({
    required String title,
    required var price,
    required BuildContext context,
    required Color color,
  }) {
    return Card(
      color: color,
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatCurrency(price)}',
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Icon(Icons.currency_lira_sharp, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
