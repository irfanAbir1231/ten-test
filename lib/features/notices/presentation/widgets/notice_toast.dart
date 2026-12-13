import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';

/// ScaffoldMessenger supplies lifetime/announcements; every visible part of the
/// toast is drawn here to match the assessment, rather than Material defaults.
SnackBar noticeToast(
  BuildContext context, {
  required String message,
  String? action,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 6),
}) {
  final c = context.colors;
  final t = context.tokens;
  return SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    elevation: 0,
    padding: EdgeInsets.zero,
    margin: EdgeInsets.fromLTRB(t.gap, 0, t.gap, t.small),
    duration: duration,
    content: Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('notice-toast'),
        constraints: const BoxConstraints(minHeight: 54),
        padding: EdgeInsets.only(left: t.gap, right: t.small),
        decoration: BoxDecoration(
          color: c.inverseSurface,
          borderRadius: BorderRadius.circular(t.radius - 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: t.small),
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.3,
                    color: c.onInverseSurface,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
            if (action != null) ...[
              SizedBox(width: t.small),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: c.inversePrimary,
                  padding: EdgeInsets.symmetric(horizontal: t.small),
                  minimumSize: const Size(48, 48),
                ),
                child: Text(
                  action.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
