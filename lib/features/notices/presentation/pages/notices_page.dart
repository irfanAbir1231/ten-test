import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/providers.dart';
import '../../../../app/theme.dart';
import '../../../preferences/presentation/preferences_controller.dart';
import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_state.dart';
import '../widgets/board_states.dart';
import '../widgets/notice_card.dart';

class NoticesPage extends ConsumerWidget {
  const NoticesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final t = context.tokens;
    final c = context.colors;
    ref.listen<NoticesState>(noticesControllerProvider, (previous, next) {
      if (next.event != null &&
          previous?.event?.sequence != next.event!.sequence) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Semantics(
                liveRegion: true,
                child: Text(next.event!.message.tr()),
              ),
              duration: const Duration(seconds: 6),
              action: SnackBarAction(
                label: 'retry'.tr(),
                onPressed: () => next.event!.retry?.call(),
              ),
            ),
          );
      }
    });
    return PopScope(
      canPop: state.expandedId == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && state.expandedId != null) {
          controller.toggleExpanded(state.expandedId!);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: RefreshIndicator(
                onRefresh: controller.load,
                child: CustomScrollView(
                  key: const PageStorageKey('notice-scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(t.large, t.gap, t.large, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: c.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.campaign_rounded,
                                    color: c.onPrimary,
                                    size: 21,
                                  ),
                                ),
                                SizedBox(width: t.small),
                                Flexible(
                                  child: Text(
                                    'app_name'.tr(),
                                    style: context.type.labelLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -.3,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  key: const Key('settings'),
                                  tooltip: 'preferences'.tr(),
                                  onPressed: () => _settings(context, ref),
                                  icon: const Icon(
                                    Icons.tune_rounded,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: t.large),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    'notices'.tr(),
                                    style: context.type.headlineLarge,
                                  ),
                                ),
                                SizedBox(width: t.small + 2),
                                Semantics(
                                  label: 'unread_count'.tr(
                                    namedArgs: {
                                      'count': state.unreadCount.toString(),
                                    },
                                  ),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: t.small + 3,
                                      vertical: t.small - 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        t.radius,
                                      ),
                                    ),
                                    child: Text(
                                      NumberFormat.decimalPattern(
                                        context.locale.languageCode,
                                      ).format(state.unreadCount),
                                      key: const Key('unread-count'),
                                      style: context.type.titleSmall?.copyWith(
                                        color: c.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: t.small),
                            Text(
                              'subtitle'.tr(),
                              style: context.type.bodyMedium?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                            SizedBox(height: t.large),
                            Container(
                              padding: EdgeInsets.all(t.gap),
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                borderRadius: BorderRadius.circular(t.radius),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_outlined,
                                    color: c.primary,
                                    size: 24,
                                  ),
                                  SizedBox(width: t.gap - 4),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'your_board'.tr(),
                                          style: context.type.labelLarge
                                              ?.copyWith(
                                                color: c.onSurface,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        SizedBox(height: t.small - 4),
                                        Text(
                                          'board_hint'.tr(),
                                          style: context.type.bodySmall
                                              ?.copyWith(
                                                color: c.onSurfaceVariant,
                                                height: 1.5,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: t.large),
                            Row(
                              children: [
                                Expanded(
                                  child: _tab(
                                    context,
                                    'all',
                                    !state.unreadOnly,
                                    () => controller.filterUnread(false),
                                  ),
                                ),
                                SizedBox(width: t.small),
                                Expanded(
                                  child: _tab(
                                    context,
                                    'unread',
                                    state.unreadOnly,
                                    () => controller.filterUnread(true),
                                  ),
                                ),
                                Tooltip(
                                  message: 'mark_all_scope'.tr(),
                                  child: IconButton(
                                    key: const Key('mark-all'),
                                    tooltip: 'mark_all'.tr(),
                                    onPressed:
                                        state.loading ||
                                            state.unreadCount == 0 ||
                                            state.pending.isNotEmpty
                                        ? null
                                        : controller.markAllRead,
                                    icon: const Icon(Icons.done_all_rounded),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: t.small),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final category in [
                                    'all',
                                    'classes',
                                    'exams',
                                    'general',
                                  ])
                                    Padding(
                                      padding: EdgeInsets.only(right: t.small),
                                      child: ChoiceChip(
                                        key: Key('category-$category'),
                                        showCheckmark: false,
                                        avatar: category == 'all'
                                            ? null
                                            : Icon(
                                                categoryIcon(category),
                                                size: 16,
                                              ),
                                        label: Text('category_$category'.tr()),
                                        selected: state.category == category,
                                        onSelected: (_) =>
                                            controller.filterCategory(category),
                                        labelStyle: context.type.labelMedium
                                            ?.copyWith(
                                              color: state.category == category
                                                  ? c.primary
                                                  : c.onSurfaceVariant,
                                            ),
                                        selectedColor: c.primaryContainer,
                                        backgroundColor:
                                            c.surfaceContainerLowest,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: t.small,
                                          vertical: t.small - 2,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: t.gap),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      (state.loading
                                              ? 'loading'
                                              : state.unreadOnly
                                              ? 'unread_notices'
                                              : 'all_notices')
                                          .tr(),
                                      style: context.type.labelMedium?.copyWith(
                                        color: c.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.swap_vert_rounded,
                                    size: 14,
                                    color: c.onSurfaceVariant,
                                  ),
                                  SizedBox(width: t.small - 4),
                                  Text(
                                    'time_order'.tr(),
                                    style: context.type.labelSmall?.copyWith(
                                      color: c.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ..._content(context, ref, state),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(t.large),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 14,
                              color: c.onSurfaceVariant,
                            ),
                            SizedBox(width: t.small),
                            Flexible(
                              child: Text(
                                'footer'.tr(),
                                textAlign: TextAlign.center,
                                style: context.type.labelSmall?.copyWith(
                                  color: c.onSurfaceVariant,
                                ),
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
          ),
        ),
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    String text,
    bool selected,
    VoidCallback tap,
  ) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected
          ? context.colors.onSurface
          : context.colors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(context.tokens.radius),
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(context.tokens.radius),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.tokens.large,
            vertical: context.tokens.gap - 2,
          ),
          child: Text(
            text.tr(),
            style: context.type.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: selected
                  ? context.colors.surface
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    NoticesState state,
  ) {
    final controller = ref.read(noticesControllerProvider.notifier);
    final t = context.tokens;
    if (state.loading) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: t.large),
          sliver: SliverList.separated(
            itemCount: 5,
            itemBuilder: (_, index) =>
                NoticeSkeleton(key: Key('skeleton-$index')),
            separatorBuilder: (_, _) => SizedBox(height: t.gap - 4),
          ),
        ),
      ];
    }
    if (state.error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: BoardMessage(
            key: const Key('load-error'),
            icon: Icons.wifi_off_rounded,
            title: 'load_error_title',
            body: state.error == NoticeFailure.offline
                ? 'offline'
                : 'load_error_body',
            action: 'retry',
            error: true,
            onAction: controller.load,
          ),
        ),
      ];
    }
    if (state.visible.isEmpty) {
      final filtered = state.category != 'all';
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: BoardMessage(
            key: const Key('empty-state'),
            icon: state.unreadOnly
                ? Icons.task_alt_rounded
                : Icons.inbox_outlined,
            title: filtered
                ? 'category_empty'
                : state.unreadOnly
                ? 'caught_up'
                : 'empty_title',
            body: filtered
                ? 'category_empty_body'
                : state.unreadOnly
                ? 'caught_up_body'
                : 'empty_body',
            action: filtered
                ? 'clear_filters'
                : state.unreadOnly
                ? 'view_all'
                : 'refresh',
            onAction: () {
              if (filtered) {
                controller.filterCategory('all');
              } else if (state.unreadOnly) {
                controller.filterUnread(false);
              } else {
                controller.load();
              }
            },
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: t.large),
        sliver: SliverList.separated(
          itemCount: state.visible.length,
          separatorBuilder: (_, _) => SizedBox(height: t.gap - 4),
          itemBuilder: (context, index) {
            final notice = state.visible[index];
            return Dismissible(
              key: ValueKey(notice.id),
              direction: state.pending.isNotEmpty
                  ? DismissDirection.none
                  : DismissDirection.horizontal,
              confirmDismiss: (_) async {
                _toggleRead(context, ref, notice);
                return false;
              },
              background: _swipeBackground(context, notice),
              secondaryBackground: _swipeBackground(context, notice, end: true),
              child: NoticeCard(
                key: Key('card-${notice.id}'),
                notice: notice,
                expanded: state.expandedId == notice.id,
                pending: state.pending.contains(notice.id),
                onTap: () => controller.toggleExpanded(notice.id),
                onToggleRead: () => _toggleRead(context, ref, notice),
                onAttachment: () =>
                    _openAttachment(context, notice.attachment!),
              ),
            );
          },
        ),
      ),
    ];
  }

  Widget _swipeBackground(BuildContext context, Notice n, {bool end = false}) =>
      Container(
        alignment: end ? Alignment.centerRight : Alignment.centerLeft,
        padding: EdgeInsets.all(context.tokens.large),
        decoration: BoxDecoration(
          color: context.colors.primaryContainer,
          borderRadius: BorderRadius.circular(context.tokens.radius),
        ),
        child: Icon(
          n.isRead ? Icons.mark_email_unread_outlined : Icons.done_all_rounded,
          color: context.colors.primary,
        ),
      );

  void _toggleRead(BuildContext context, WidgetRef ref, Notice notice) {
    final controller = ref.read(noticesControllerProvider.notifier);
    controller.retainForUndo(notice.id);
    final future = controller
        .setRead(notice.id, !notice.isRead)
        .then(
          (success) =>
              (success: success, revision: controller.revisionFor(notice.id)),
        );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text((notice.isRead ? 'marked_unread' : 'marked_read').tr()),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'undo'.tr(),
            onPressed: () async {
              final receipt = await future;
              if (!context.mounted ||
                  !receipt.success ||
                  controller.revisionFor(notice.id) != receipt.revision) {
                return;
              }
              final current = ref
                  .read(noticesControllerProvider)
                  .notices
                  .where((n) => n.id == notice.id);
              if (current.isNotEmpty && current.first.isRead != notice.isRead) {
                await controller.setRead(notice.id, notice.isRead);
              }
            },
          ),
        ),
      );
  }

  Future<void> _openAttachment(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    var launched = false;
    try {
      if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } on Object {
      launched = false;
    }
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('attachment_failed'.tr())));
    }
  }

  void _settings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Consumer(
        builder: (context, sheetRef, _) {
          final mode = sheetRef.watch(appearanceProvider);
          final demo = sheetRef.watch(demoControlsProvider);
          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.tokens.large,
                  0,
                  context.tokens.large,
                  context.tokens.large,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('preferences'.tr(), style: context.type.headlineSmall),
                    SizedBox(height: context.tokens.gap),
                    Text('language'.tr(), style: context.type.titleSmall),
                    SizedBox(height: context.tokens.small),
                    Wrap(
                      spacing: context.tokens.small,
                      children: [
                        for (final locale in ['en', 'bn'])
                          ChoiceChip(
                            label: Text('language_$locale'.tr()),
                            selected: context.locale.languageCode == locale,
                            onSelected: (_) async {
                              await context.setLocale(Locale(locale));
                            },
                          ),
                      ],
                    ),
                    SizedBox(height: context.tokens.gap),
                    Text('appearance'.tr(), style: context.type.titleSmall),
                    SizedBox(height: context.tokens.small),
                    Wrap(
                      spacing: context.tokens.small,
                      children: [
                        for (final value in ThemeMode.values)
                          ChoiceChip(
                            label: Text('theme_${value.name}'.tr()),
                            selected: mode == value,
                            onSelected: (_) => sheetRef
                                .read(appearanceProvider.notifier)
                                .select(value),
                          ),
                      ],
                    ),
                    if (kDebugMode) ...[
                      SizedBox(height: context.tokens.large),
                      const Divider(),
                      Text('debug_tools'.tr(), style: context.type.titleMedium),
                      Text('debug_hint'.tr(), style: context.type.bodySmall),
                      ListenableBuilder(
                        listenable: demo,
                        builder: (context, _) => Column(
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('fail_load'.tr()),
                              value: demo.failNextLoad,
                              onChanged: (v) =>
                                  demo.change(() => demo.failNextLoad = v),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('fail_save'.tr()),
                              value: demo.failNextSave,
                              onChanged: (v) =>
                                  demo.change(() => demo.failNextSave = v),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('empty_dataset'.tr()),
                              value: demo.empty,
                              onChanged: (v) {
                                demo.change(() => demo.empty = v);
                                ref
                                    .read(noticesControllerProvider.notifier)
                                    .load();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('simulate_offline'.tr()),
                              value: demo.offline,
                              onChanged: (v) =>
                                  demo.change(() => demo.offline = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: context.tokens.gap),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text('done'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
