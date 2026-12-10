import 'package:flutter/material.dart';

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
    final spans = <TextSpan>[];
    var cursor = 0;
    for (final match in RegExp(r'[A-Za-z][A-Za-z0-9 ._/-]*').allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      spans.add(
        TextSpan(
          text: match[0],
          style: const TextStyle(fontFamily: 'Inter'),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
