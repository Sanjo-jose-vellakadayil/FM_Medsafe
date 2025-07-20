import 'package:flutter/material.dart';

class LoginTextField extends StatefulWidget {
  final String label;
  final IconData? icon;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final AutovalidateMode? autovalidateMode;

  const LoginTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.obscureText = false,
    this.autovalidateMode,
  });

  @override
  State<LoginTextField> createState() => _LoginTextFieldState();
}

class _LoginTextFieldState extends State<LoginTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText; // initial obscure state for password fields
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60, // consistent height for all fields
      child: TextFormField(
        controller: widget.controller,
        autovalidateMode: widget.autovalidateMode,
        validator: widget.validator,
        keyboardType: widget.keyboardType,
        obscureText: _obscure, // toggles if password
        decoration: InputDecoration(
          hintText: widget.label,
          hintStyle: TextStyle(
            color: Colors.grey,
            fontSize: 18,
            fontWeight: FontWeight.normal,
          ),
          prefixIcon:
              widget.icon != null
                  ? Padding(
                    padding: const EdgeInsets.only(left: 25, right: 17),
                    child: Icon(widget.icon),
                  )
                  : null,
          prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon:
              widget.obscureText
                  ? Padding(
                    padding: const EdgeInsets.only(right: 15),
                    child: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscure = !_obscure; // toggle password visibility
                        });
                      },
                    ),
                  )
                  : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(50)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide(color: Colors.black54, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(50),
            borderSide: BorderSide(
              color: const Color.fromARGB(255, 3, 49, 230),
              width: 1,
            ),
          ),
          // Adjust content padding to match layout when icon is used
          contentPadding: EdgeInsets.only(
            top: 16,
            bottom: 15,
            left: widget.icon != null ? 76 : 20,
            right: 16,
          ),
        ),
      ),
    );
  }
}
