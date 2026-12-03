import 'package:flutter/material.dart';
import 'package:powerbunkhost/core/tokens.dart';

/// Confirmation dialog in the app's style. Returns true only if the user
/// taps the confirm button.
Future<bool> showPbConfirm(
    BuildContext context, {
      required String title,
      required String message,
      required String confirmLabel,
      bool destructive = true,
    }) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: PbColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PbRadii.card),
      ),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      title: Text(title, style: PbText.cardTitle),
      content: Text(message, style: PbText.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text('Cancel', style: _style(PbColors.indigo)),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            confirmLabel,
            style: _style(destructive ? PbColors.error : PbColors.blue),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

TextStyle _style(Color c) => TextStyle(
  fontFamily: PbText.family,
  fontSize: 15.5,
  fontWeight: FontWeight.w800,
  color: c,
);