import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme.dart';
import '../../../notices/presentation/controllers/notices_controller.dart';
import '../preferences_controller.dart';

void showBoardPreferences(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Consumer(
      builder: (context, sheetRef, _) {
        final mode = sheetRef.watch(appearanceProvider);
        final demo = sheetRef.watch(demoControlsProvider);
        final locale = Localizations.localeOf(context);
        return FractionallySizedBox(
          heightFactor: kDebugMode ? .82 : .55,
          child: SafeArea(
            top: false,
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
                    Text(
                      'preferences'.tr(context: context),
                      style: context.type.headlineSmall,
                    ),
                    SizedBox(height: context.tokens.gap),
                    Text(
                      'language'.tr(context: context),
                      style: context.type.titleSmall,
                    ),
                    SizedBox(height: context.tokens.small),
                    Wrap(
                      spacing: context.tokens.small,
                      children: [
                        for (final language in ['en', 'bn'])
                          ChoiceChip(
                            label: Text(
                              'language_$language'.tr(context: context),
                            ),
                            selected: locale.languageCode == language,
                            onSelected: (selected) async {
                              if (selected) {
                                await context.setLocale(Locale(language));
                              }
                            },
                          ),
                      ],
                    ),
                    SizedBox(height: context.tokens.gap),
                    Text(
                      'appearance'.tr(context: context),
                      style: context.type.titleSmall,
                    ),
                    SizedBox(height: context.tokens.small),
                    Wrap(
                      spacing: context.tokens.small,
                      children: [
                        for (final value in ThemeMode.values)
                          ChoiceChip(
                            label: Text(
                              'theme_${value.name}'.tr(context: context),
                            ),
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
                      Text(
                        'debug_tools'.tr(context: context),
                        style: context.type.titleMedium,
                      ),
                      Text(
                        'debug_hint'.tr(context: context),
                        style: context.type.bodySmall,
                      ),
                      ListenableBuilder(
                        listenable: demo,
                        builder: (context, _) => Column(
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('fail_load'.tr(context: context)),
                              value: demo.failNextLoad,
                              onChanged: (v) =>
                                  demo.change(() => demo.failNextLoad = v),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('fail_save'.tr(context: context)),
                              value: demo.failNextSave,
                              onChanged: (v) =>
                                  demo.change(() => demo.failNextSave = v),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text('empty_dataset'.tr(context: context)),
                              value: demo.empty,
                              onChanged: (v) {
                                demo.change(() => demo.empty = v);
                                sheetRef
                                    .read(noticesControllerProvider.notifier)
                                    .load();
                              },
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'simulate_offline'.tr(context: context),
                              ),
                              value: demo.offline,
                              onChanged: (v) =>
                                  demo.change(() => demo.offline = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: context.tokens.gap),
                    if (kDebugMode)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: Text('reset_data'.tr(context: context)),
                        onPressed:
                            sheetRef
                                .read(noticesControllerProvider)
                                .pending
                                .isNotEmpty
                            ? null
                            : () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final reset = sheetRef.read(
                                  resetNoticesProvider,
                                );
                                final controller = sheetRef.read(
                                  noticesControllerProvider.notifier,
                                );
                                final failure = 'reset_failed'.tr(
                                  context: context,
                                );
                                Navigator.pop(sheetContext);
                                try {
                                  demo.change(() {
                                    demo.empty = false;
                                    demo.offline = false;
                                    demo.failNextLoad = false;
                                    demo.failNextSave = false;
                                  });
                                  await reset();
                                  await controller.load();
                                } on Object {
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(failure)),
                                  );
                                }
                              },
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: Text('done'.tr(context: context)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
