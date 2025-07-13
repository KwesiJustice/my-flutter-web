import 'package:flutter/material.dart';

class FormContainerWidget extends StatefulWidget { // Added icon field

  const FormContainerWidget({
    super.key,
    this.controller,
    this.isPasswordField = false,
    this.fieldKey,
    this.hintText,
    this.labelText,
    this.helperText,
    this.onSaved,
    this.validator,
    this.onFieldSubmitted,
    this.inputType,
    required this.icon,
    this.suffixIcon,
  });
  final TextEditingController? controller;
  final Key? fieldKey;
  final bool? isPasswordField;
  final String? hintText;
  final String? labelText;
  final String? helperText;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? inputType;
  final IconData icon;
  final Widget? suffixIcon;

  @override
  FormContainerWidgetState createState() => FormContainerWidgetState();
}

class FormContainerWidgetState extends State<FormContainerWidget> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: const TextStyle(color: Colors.black),
      controller: widget.controller,
      keyboardType: widget.inputType,
      key: widget.fieldKey,
      obscureText: widget.isPasswordField == true ? _obscureText : false,
      onSaved: widget.onSaved,
      validator: widget.validator,
      onFieldSubmitted: widget.onFieldSubmitted,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor ?? Colors.white,
        hintText: widget.hintText,
        labelText: widget.labelText ?? widget.hintText,
        hintStyle: const TextStyle(color: Colors.black45),
        prefixIcon: Icon(widget.icon, color: Theme.of(context).colorScheme.primary),
        suffixIcon: widget.isPasswordField == true
            ? GestureDetector(
                onTap: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
                child: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: _obscureText ? Colors.grey : Theme.of(context).colorScheme.primary,
                ),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
