import 'package:flutter/material.dart';

import '../theme/typography.dart';

class RecordTextController extends TextEditingController {
  RecordTextController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final original = super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );
    // Retain Flutter's composing underline and ranges while styling Latin runs.
    TextSpan styled(TextSpan span) => TextSpan(
      style: span.style,
      children: [
        if (span.text != null) CampusTypography.recordText(span.text!),
        for (final child in span.children ?? <InlineSpan>[])
          styled(child as TextSpan),
      ],
    );
    return styled(original);
  }
}
