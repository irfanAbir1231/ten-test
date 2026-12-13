import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/theme.dart';
import '../../../preferences/presentation/widgets/preferences_sheet.dart';
import '../../domain/notice.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_state.dart';
import '../widgets/board_states.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_toast.dart';

class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage>
    with SingleTickerProviderStateMixin {
  late final _arrival = AnimationController(vsync: this, value: 1);
  late final _opacity = _arrival.drive(CurveTween(curve: Curves.easeOut));

  bool _artworkWarmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_artworkWarmed) return;
    _artworkWarmed = true;
    for (final artwork in NoticeArtwork.values) {
      unawaited(precacheImage(artwork.image, context));
    }
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final hasList = state.notices.isNotEmpty;
    ref.listen<NoticesState>(noticesControllerProvider, (previous, next) {
      if (previous?.loading == true && !next.loading) {
        final duration = context.motion;
        if (duration != Duration.zero) {
          _arrival.duration = duration;
          _arrival.forward(from: 0);
        }
      } else if (next.loading) {
        _arrival.value = 1;
      }
      if (next.event != null &&
          previous?.event?.sequence != next.event!.sequence) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            noticeToast(
              context,
              message: next.event!.message.tr(context: context),
              action: 'retry'.tr(context: context),
              onAction: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                next.event!.retry?.call();
              },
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
        appBar: _appBar(context, state),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: RefreshIndicator(
                onRefresh: controller.load,
                child: CustomScrollView(
                  key: const PageStorageKey('notice-scroll'),
                  // Lay out nearby cards before a fast fling reaches them.
                  scrollCacheExtent: const ScrollCacheExtent.viewport(.75),
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    if (hasList) _filters(context, state),
                    ..._content(context, ref, state).map(
                      (sliver) => SliverFadeTransition(
                        opacity: _opacity,
                        sliver: sliver,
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

  PreferredSizeWidget _appBar(BuildContext context, NoticesState state) {
    final c = context.colors;
    final t = context.tokens;
    final hasList = state.notices.isNotEmpty;
    final enabled =
        !state.loading && state.unreadCount > 0 && state.pending.isEmpty;
    final scaler = MediaQuery.textScalerOf(context);
    return AppBar(
      key: const Key('notices-app-bar'),
      automaticallyImplyLeading: false,
      scrolledUnderElevation: 0,
      toolbarHeight: (scaler.scale(20) * 2.5 + 12).clamp(60.0, double.infinity),
      flexibleSpace: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: t.gap),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Row(
                      children: [
                        Flexible(
                          child: SizedBox(
                            width: scaler.scale(24) * 3.8,
                            child: FittedBox(
                              alignment: AlignmentDirectional.centerStart,
                              fit: BoxFit.scaleDown,
                              child: GestureDetector(
                                // Debug scenarios can hide the settings icon.
                                onLongPress: kDebugMode && !hasList
                                    ? () => showBoardPreferences(context)
                                    : null,
                                child: Text(
                                  'notices'.tr(context: context),
                                  style: context.type.headlineSmall,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (hasList) ...[
                          SizedBox(width: t.small),
                          Semantics(
                            label: 'unread_count'.tr(
                              context: context,
                              namedArgs: {
                                'count': state.unreadCount.toString(),
                              },
                            ),
                            excludeSemantics: true,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c.primaryContainer,
                                borderRadius: BorderRadius.circular(t.radius),
                              ),
                              child: Text(
                                NumberFormat.decimalPattern(
                                  Localizations.localeOf(context).languageCode,
                                ).format(state.unreadCount),
                                key: const Key('unread-count'),
                                style: context.type.labelSmall?.copyWith(
                                  color: c.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (hasList) ...[
                    SizedBox(width: t.small),
                    Expanded(
                      flex: 6,
                      child: TextButton(
                        key: const Key('mark-all'),
                        style: TextButton.styleFrom(
                          foregroundColor: c.primary,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 48),
                          alignment: AlignmentDirectional.centerEnd,
                        ),
                        onPressed: enabled
                            ? ref
                                  .read(noticesControllerProvider.notifier)
                                  .markAllRead
                            : null,
                        child: Text(
                          'mark_all'.tr(context: context),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: enabled
                                ? c.primary
                                : c.primary.withValues(alpha: .45),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters(BuildContext context, NoticesState state) {
    final t = context.tokens;
    final controller = ref.read(noticesControllerProvider.notifier);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(t.gap, t.small, t.gap, t.small + 4),
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: t.small,
                runSpacing: t.small,
                children: [
                  _filter(
                    context,
                    'all',
                    56,
                    !state.unreadOnly && state.category == 'all',
                    () => controller.selectFilter(),
                  ),
                  _filter(
                    context,
                    'unread',
                    102,
                    state.unreadOnly && state.category == 'all',
                    () => controller.selectFilter(unreadOnly: true),
                  ),
                  _filter(
                    context,
                    'category_exams',
                    94,
                    state.category == 'exams',
                    () => controller.selectFilter(category: 'exams'),
                    key: const Key('category-exams'),
                  ),
                  _filter(
                    context,
                    'category_classes',
                    108,
                    state.category == 'classes',
                    () => controller.selectFilter(category: 'classes'),
                    key: const Key('category-classes'),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('settings'),
              tooltip: 'preferences'.tr(context: context),
              icon: const Icon(Icons.tune_rounded),
              color: context.colors.primary,
              onPressed: () => showBoardPreferences(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filter(
    BuildContext context,
    String label,
    double width,
    bool selected,
    VoidCallback onTap, {
    Key? key,
  }) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        key: key,
        color: selected ? c.primary : c.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? c.primary : c.outline, width: 2),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = MediaQuery.textScalerOf(context).scale(20);
              return SizedBox(
                width: (width + (size - 20) * 2.8).clamp(
                  0.0,
                  constraints.maxWidth,
                ),
                height: size * 1.4 + 10,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label.tr(context: context),
                        style: context.type.labelLarge?.copyWith(
                          color: selected ? c.onPrimary : c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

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
          padding: EdgeInsets.symmetric(horizontal: t.gap),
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
            icon: Icons.warning_amber_rounded,
            title: 'load_error_title',
            body: 'load_error_body',
            action: 'retry',
            error: true,
            onAction: controller.load,
          ),
        ),
      ];
    }
    final visible = state.visible;
    if (visible.isEmpty) {
      final filtered = state.category != 'all';
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: BoardMessage(
            key: const Key('empty-state'),
            showAction: false,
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
    final indices = {for (var i = 0; i < visible.length; i++) visible[i].id: i};
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(t.gap, 0, t.gap, t.gap),
        sliver: SliverList.separated(
          itemCount: visible.length,
          findItemIndexCallback: (key) =>
              indices[(key as ValueKey<String>).value],
          separatorBuilder: (_, _) => SizedBox(height: t.gap - 4),
          itemBuilder: (context, index) {
            final notice = visible[index];
            return Dismissible(
              key: ValueKey(notice.id),
              direction: state.pending.isNotEmpty
                  ? DismissDirection.none
                  : DismissDirection.horizontal,
              confirmDismiss: (_) async {
                _toggleRead(this.context, ref, notice);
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
                onToggleRead: () => _toggleRead(this.context, ref, notice),
                onAttachment: () =>
                    _openAttachment(this.context, notice.attachment!),
              ),
            );
          },
        ),
      ),
    ];
  }

  Widget _swipeBackground(
    BuildContext context,
    Notice n, {
    bool end = false,
  }) => Container(
    alignment: end ? Alignment.centerRight : Alignment.centerLeft,
    padding: EdgeInsets.all(context.tokens.large),
    decoration: BoxDecoration(
      color: context.colors.primaryContainer,
      borderRadius: BorderRadius.circular(context.tokens.radius),
    ),
    child: Row(
      mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Icon(
          n.isRead ? Icons.mark_email_unread_outlined : Icons.done_all_rounded,
          color: context.colors.primary,
        ),
        SizedBox(width: context.tokens.small),
        Flexible(
          child: Text(
            (n.isRead ? 'mark_unread' : 'mark_read').tr(context: context),
            style: TextStyle(color: context.colors.primary),
          ),
        ),
      ],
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
        noticeToast(
          context,
          message: (notice.isRead ? 'marked_unread' : 'marked_read').tr(
            context: context,
          ),
          duration: const Duration(seconds: 5),
          action: 'undo'.tr(context: context),
          onAction: () async {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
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
      ScaffoldMessenger.of(context).showSnackBar(
        noticeToast(context, message: 'attachment_failed'.tr(context: context)),
      );
    }
  }
}
