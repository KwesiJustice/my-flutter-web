import 'package:flutter/material.dart';
// import 'package:pos/colors/colors.dart';

class SizedText extends StatelessWidget {
  const SizedText({
    super.key,
    required this.text,
    required this.color,
    this.fontSize = 16,
    this.segmentWidth = 4,
  });
  final String text;
  final Color color;
  final double fontSize;
  final double segmentWidth;

  @override
  Widget build(BuildContext context) {
    final Size textSize = _textSize(
      text,
      TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
      ),
    );
    return Semantics(
      label: text,
      child: Column(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              color: color,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(
            height: 5,
          ),
          Row(
            children: [
              for (int i = 0; i < (textSize.width / segmentWidth).floor(); i++)
                i.isEven
                    ? Container(
                        width: segmentWidth,
                        color: color,
                        height: 2,
                      )
                    : Container(
                        width: segmentWidth,
                        color: Colors.white,
                        height: 2,
                      ),
            ],
          )
        ],
      ),
    );
  }

  Size _textSize(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    return textPainter.size;
  }
}
