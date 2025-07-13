import 'package:flutter/material.dart';
import 'package:pos/colors/colors.dart';

class AppButtons extends StatelessWidget {
  const AppButtons(
    {
      super.key,
       this.fontSize = 20,
        required this.icon,
         this.onTap,
          this.background = AppColor.mainColor,
           this.iconColor = Colors.white,
            this.textColor = AppColor.mainColor, 
              this.text,
              this.size = 40,
            }
            );
  final double? fontSize;
  final IconData icon;
  final Function()? onTap;
  final Color? background;
  final Color? iconColor;
  final Color? textColor;
  final String? text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text ?? 'icon button',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(size / 2),
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(size / 2),
                  color: background,
                ),
                child: Icon(icon, size: size * 0.75, color: iconColor),
              ),
              if (text != null)
                Text(
                  text!,
                  style: TextStyle(
                    fontSize: fontSize,
                    color: textColor,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}