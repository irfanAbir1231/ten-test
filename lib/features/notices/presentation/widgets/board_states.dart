import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';

class BoardMessage extends StatelessWidget {
  const BoardMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.error = false,
  });
  final IconData icon;
  final String title, body, action;
  final VoidCallback onAction;
  final bool error;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.tokens;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: t.large, vertical: t.large * 2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: error ? c.errorContainer : c.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 38,
              color: error ? c.onErrorContainer : c.primary,
            ),
          ),
          SizedBox(height: t.large),
          Text(
            title.tr(),
            style: context.type.headlineSmall,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: t.small),
          Text(
            body.tr(),
            style: context.type.bodyMedium?.copyWith(color: c.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: t.large),
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(
              error ? Icons.refresh_rounded : Icons.arrow_forward_rounded,
              size: 18,
            ),
            label: Text(action.tr()),
          ),
        ],
      ),
    );
  }
}

class NoticeSkeleton extends StatefulWidget {
  const NoticeSkeleton({super.key});
  @override
  State<NoticeSkeleton> createState() => _NoticeSkeletonState();
}

class _NoticeSkeletonState extends State<NoticeSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat(reverse: true);
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: 'loading'.tr(),
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) => Opacity(
            opacity: MediaQuery.disableAnimationsOf(context)
                ? 1
                : .5 + _pulse.value * .5,
            child: Container(
              padding: EdgeInsets.all(t.gap),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(t.radius),
                border: Border.all(color: context.colors.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _block(context, 44, 44),
                  SizedBox(width: t.gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _block(context, 100, 10),
                        SizedBox(height: t.gap),
                        _block(context, double.infinity, 13),
                        SizedBox(height: t.small),
                        _block(context, 140, 13),
                        SizedBox(height: t.small),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _block(BuildContext context, double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(context.tokens.small),
    ),
  );
}
