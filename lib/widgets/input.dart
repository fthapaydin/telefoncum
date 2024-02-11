import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class CustomInput extends StatefulWidget {
  const CustomInput({
    super.key,
    required this.title,
    this.placeHolder = '',
    this.isSecure = false,
    required this.icon,
    required this.controller,
  });
  final String title;
  final Icon icon;
  final bool? isSecure;
  final String? placeHolder;
  final TextEditingController controller;

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: HexColor("FFFFFF"),
            borderRadius: BorderRadius.circular(10.0),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6.0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          height: 50.0,
          child: TextField(
            obscureText: widget.isSecure!,
            textAlignVertical: TextAlignVertical.top,
            controller: widget.controller,
            style: const TextStyle(
              color: Colors.black,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(top: 12.0),
              prefixIcon: widget.icon,
              hintText:
                  widget.placeHolder == '' ? widget.title : widget.placeHolder,
              hintStyle: const TextStyle(
                color: Colors.black26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
