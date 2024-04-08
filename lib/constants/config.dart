import 'package:hexcolor/hexcolor.dart';
import 'package:intl/intl.dart';

class ConfigConstant {
  static const String baseUrl = "https://alikvkli.dev/api";
  static HexColor primaryColor = HexColor("#55a3e6");

  static String formatCurrency(var price) {
    final formatter = NumberFormat("#,##0.00", "tr_TR");
    return '${formatter.format(price)} TL';
  }
}
