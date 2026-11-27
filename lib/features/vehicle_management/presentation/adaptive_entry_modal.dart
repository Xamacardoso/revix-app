import 'dart:math' as math;

import 'package:flutter/material.dart';

const double _desktopModalBreakpoint = 720;

Future<T?> showAdaptiveEntryModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final screenSize = MediaQuery.sizeOf(context);
  if (screenSize.width >= _desktopModalBreakpoint) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) {
        final media = MediaQuery.of(dialogContext);
        final availableHeight = media.size.height - media.viewInsets.bottom;
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: math.min(760, media.size.width - 48),
            height: math.min(820, availableHeight - 48),
            child: builder(dialogContext),
          ),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      final availableHeight = media.size.height - media.viewInsets.bottom;
      return AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: availableHeight * .94,
          child: builder(sheetContext),
        ),
      );
    },
  );
}
