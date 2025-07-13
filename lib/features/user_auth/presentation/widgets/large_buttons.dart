
import 'package:flutter/material.dart';
import 'package:pos/colors/colors.dart';

class AppLargeButton extends StatelessWidget {

  const AppLargeButton(
    {
      super.key,
      this.backgroundColor = AppColor.mainColor,
      this.textColor,
      this.onTap,
      this.isBorder = false,
      required this.text,
      this.fontSize = 30,
    }
  );
  final Color? backgroundColor;
  final Color? textColor;
  final Function()? onTap;
  final bool isBorder;
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      button: true,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            margin: const EdgeInsets.only(left: 30, right: 30),
            height: 60,
            width: MediaQuery.of(context).size.width - 60,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: isBorder
                  ? Border.all(width: 2, color: AppColor.mainColor)
                  : null,
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: fontSize,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}