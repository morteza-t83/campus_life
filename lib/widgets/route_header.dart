import 'package:flutter/material.dart';

Widget? routeBackButton(BuildContext context) {
  if (ModalRoute.of(context)?.impliesAppBarDismissal != true) return null;
  final colors = Theme.of(context).colorScheme;
  return Center(
    child: BackButton(
      color: colors.primary,
      style: IconButton.styleFrom(
        backgroundColor: colors.primaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
  );
}
