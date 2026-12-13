import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;

import '../../../../app/theme.dart';
import '../../domain/notice.dart';
import 'inline_expansion.dart';

IconData categoryIcon(String category) => switch (category) {
  'classes' => Icons.school_outlined,
  'exams' => Icons.assignment_outlined,
  _ => Icons.campaign_outlined,
};

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.pending,
    required this.onTap,
    required this.onToggleRead,
    required this.onAttachment,
  });
  final Notice notice;
  final bool expanded, pending;
  final VoidCallback onTap, onToggleRead, onAttachment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.tokens;
    final language = Localizations.localeOf(context).languageCode;
    final alternate = language == 'bn' ? 'en' : 'bn';
    final scaler = MediaQuery.textScalerOf(context);
    final time = DateFormat.Hm(language)
        .format(DateFormat('HH:mm:ss').parse(notice.publishedAt));
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(
          color: c.outlineVariant.withValues(
            alpha: notice.isRead && !expanded ? .55 : 1,
          ),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(t.radius),
        child: Material(
          color: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                onTap: onTap,
                button: true,
                expanded: expanded,
                customSemanticsActions: pending
                    ? null
                    : {
                        CustomSemanticsAction(
                          label: (notice.isRead ? 'mark_unread' : 'mark_read')
                              .tr(context: context),
                        ): onToggleRead,
                      },
                label:
                    '${notice.title(language)}, ${notice.isRead ? 'read'.tr(context: context) : 'new'.tr(context: context)}',
                child: Opacity(
                  opacity: notice.isRead && !expanded
                      ? (Theme.of(context).brightness == Brightness.dark
                            ? .65
                            : .45)
                      : 1,
                  child: InkWell(
                    onTap: onTap,
                    excludeFromSemantics: true,
                    child: Padding(
                      padding: EdgeInsets.all(t.gap),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.primaryContainer,
                              borderRadius: BorderRadius.circular(t.gap),
                            ),
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.matrix([
                                .2126,
                                .7152,
                                .0722,
                                0,
                                0,
                                .2126,
                                .7152,
                                .0722,
                                0,
                                0,
                                .2126,
                                .7152,
                                .0722,
                                0,
                                0,
                                0,
                                0,
                                0,
                                1,
                                0,
                              ]),
                              child: Text(
                                notice.isRead && !expanded
                                    ? '📄'
                                    : notice.titleEn.toLowerCase().contains(
                                        'recording',
                                      )
                                    ? '🎥'
                                    : '📢',
                                style: const TextStyle(fontSize: 26),
                              ),
                            ),
                          ),
                          SizedBox(width: t.gap - 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ReserveTranslationHeight(
                                  text: notice.title(alternate),
                                  locale: Locale(alternate),
                                  style: context.type.titleMedium!,
                                  child: Text(
                                    notice.title(language),
                                    style: context.type.titleMedium,
                                  ),
                                ),
                                SizedBox(
                                  height: scaler.scale(20) * 1.4,
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '$time · ${'category_${notice.category}'.tr(context: context)}',
                                        style: context.type.bodyLarge?.copyWith(
                                          color: c.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!notice.isRead)
                            Padding(
                              padding: EdgeInsets.only(left: t.small + 4),
                              child: SizedBox(
                                width: scaler.scale(20) * 2.25,
                                child: FittedBox(
                                  alignment: AlignmentDirectional.centerEnd,
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'new'.tr(context: context),
                                    style: context.type.labelLarge?.copyWith(
                                      color: c.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              InlineExpansion(
                expanded: expanded,
                duration: context.motion,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(t.gap, 0, t.gap, t.gap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReserveTranslationHeight(
                        text: notice.body(alternate),
                        locale: Locale(alternate),
                        style: context.type.bodyMedium!,
                        child: SelectableText(
                          notice.body(language),
                          style: context.type.bodyMedium?.copyWith(
                            color: c.onSurface,
                          ),
                        ),
                      ),
                      if (notice.attachment != null)
                        Padding(
                          padding: EdgeInsets.only(top: t.small),
                          child: ActionChip(
                            avatar: const Icon(
                              Icons.attach_file_rounded,
                              size: 17,
                            ),
                            label: Text('attachment'.tr(context: context)),
                            onPressed: onAttachment,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reserves enough space for either language without painting the inactive text.
class _ReserveTranslationHeight extends StatelessWidget {
  const _ReserveTranslationHeight({
    required this.text,
    required this.locale,
    required this.style,
    required this.child,
  });

  final String text;
  final Locale locale;
  final TextStyle style;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: locale,
      )..layout(maxWidth: constraints.maxWidth);
      final height = painter.height;
      painter.dispose();
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: child,
      );
    },
  );
}
