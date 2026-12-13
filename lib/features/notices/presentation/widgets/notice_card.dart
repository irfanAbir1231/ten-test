import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/theme.dart';
import '../../domain/notice.dart';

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
    final language = context.locale.languageCode;
    final time = DateFormat.jm(
      language,
    ).format(DateFormat('HH:mm:ss').parse(notice.publishedAt));
    return AnimatedContainer(
      duration: context.motion,
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(t.radius),
        border: Border.all(
          color: expanded
              ? c.primary
              : notice.isRead
              ? c.outlineVariant
              : c.primary.withValues(alpha: .4),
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
                button: true,
                expanded: expanded,
                label:
                    '${notice.title(language)}, ${notice.isRead ? 'read'.tr() : 'new'.tr()}',
                child: InkWell(
                  onTap: onTap,
                  excludeFromSemantics: true,
                  child: Padding(
                    padding: EdgeInsets.all(t.gap),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: notice.isRead
                                ? c.surfaceContainerHighest.withValues(
                                    alpha: .5,
                                  )
                                : c.primaryContainer,
                            borderRadius: BorderRadius.circular(t.small + 4),
                          ),
                          child: Icon(
                            categoryIcon(notice.category),
                            size: 23,
                            color: notice.isRead
                                ? c.onSurfaceVariant
                                : c.primary,
                          ),
                        ),
                        SizedBox(width: t.gap - 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'category_${notice.category}'.tr(),
                                      style: context.type.labelMedium?.copyWith(
                                        color: c.onSurfaceVariant,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: t.small,
                                    ),
                                    child: Text(
                                      '·',
                                      style: TextStyle(color: c.outline),
                                    ),
                                  ),
                                  Text(
                                    time,
                                    style: context.type.labelSmall?.copyWith(
                                      color: c.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: t.small),
                              Text(
                                notice.title(language),
                                style: context.type.titleMedium?.copyWith(
                                  color: notice.isRead
                                      ? c.onSurfaceVariant
                                      : c.onSurface,
                                  fontWeight: notice.isRead
                                      ? FontWeight.w600
                                      : FontWeight.w800,
                                ),
                              ),
                              if (!notice.isRead)
                                Padding(
                                  padding: EdgeInsets.only(top: t.small),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: c.primary,
                                      ),
                                      SizedBox(width: t.small - 2),
                                      Text(
                                        'new'.tr(),
                                        style: context.type.labelSmall
                                            ?.copyWith(
                                              color: c.primary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: t.small),
                        Padding(
                          padding: EdgeInsets.only(top: t.small),
                          child: AnimatedRotation(
                            turns: expanded ? .5 : 0,
                            duration: context.motion,
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: c.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: context.motion,
                alignment: Alignment.topCenter,
                child: expanded
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(t.gap, 0, t.gap, t.small),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 1),
                            SizedBox(height: t.gap),
                            SelectableText(
                              notice.body(language),
                              style: context.type.bodyMedium?.copyWith(
                                color: c.onSurface,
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
                                  label: Text('attachment'.tr()),
                                  onPressed: onAttachment,
                                ),
                              ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    pending
                                        ? 'saving'.tr()
                                        : notice.isRead
                                        ? 'read'.tr()
                                        : 'new'.tr(),
                                    style: context.type.labelSmall?.copyWith(
                                      color: c.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: pending ? null : onToggleRead,
                                  icon: Icon(
                                    notice.isRead
                                        ? Icons.mark_email_unread_outlined
                                        : Icons.done_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    (notice.isRead
                                            ? 'mark_unread'
                                            : 'mark_read')
                                        .tr(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
