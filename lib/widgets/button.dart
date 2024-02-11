
import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onClick,
  });

  final String text;
  final VoidCallback? onClick;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32.0),
      width: double.infinity,
      child:  ElevatedButton(
        onPressed:  onClick!,
        child: Text(
          text,
          style: TextStyle(
            color: HexColor("#000000"),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}