import 'package:flutter/material.dart';

import '../theme/typography.dart';

/// Keeps Latin runs in user-entered records in Inter within Persian text.
class RecordText extends StatelessWidget {
  const RecordText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      CampusTypography.recordText(text),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
