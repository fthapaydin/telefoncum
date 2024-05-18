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
    this.togglePasswordView,
    this.isPhone = false, // Yeni bir isPhone parametresi ekliyoruz
  });

  final String title;
  final Icon icon;
  final bool? isSecure;
  final String? placeHolder;
  final TextEditingController controller;
  final VoidCallback? togglePasswordView;
  final bool isPhone; // Yeni isPhone parametresi

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  bool _obscureText = true;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (widget.isPhone && _focusNode.hasFocus && widget.controller.text.isEmpty) {
      widget.controller.text = '+90';
    }
  }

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
            focusNode: _focusNode,
            obscureText: widget.isSecure! ? _obscureText : false,
            textAlignVertical: TextAlignVertical.top,
            controller: widget.controller,
            style: const TextStyle(
              color: Colors.black,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(top: 12.0),
              prefixIcon: widget.icon,
              suffixIcon: widget.isSecure!
                  ? IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility : Icons.visibility_off,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                        if (widget.togglePasswordView != null) {
                          widget.togglePasswordView!();
                        }
                      },
                    )
                  : null,
              hintText:
                  widget.placeHolder == '' ? widget.title : widget.placeHolder,
              hintStyle: const TextStyle(
                color: Colors.black26,
              ),
            ),
            keyboardType: widget.isPhone ? TextInputType.phone : TextInputType.text,
          ),
        ),
      ],
    );
  }
}
