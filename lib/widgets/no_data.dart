import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:lottie/lottie.dart';

class NoDataFound extends StatelessWidget {
  NoDataFound(
      {super.key,
      required this.text,
      required this.onClick,
      required this.showTitle});
  bool showTitle;
  final String text;
  final VoidCallback onClick;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showTitle)
            Column(
              children: [
                Lottie.asset('assets/animations/connection_refused.json'),
                const Text("Sunucu ile bağlantı kurulamadı!"),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all(
                      HexColor("212121"),
                    ),
                  ),
                  onPressed: onClick,
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
          if (!showTitle)
            Column(
              children: [
                Lottie.asset('assets/animations/no_data.json'),
                const Text("Gösterilecek herhangi bir veri mevcut değil."),

              ],
            ),
        ],
      ),
    );
  }
}
