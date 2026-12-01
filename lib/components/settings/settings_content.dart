import 'package:bit_flow/components/about_content.dart';
import 'package:bit_flow/components/server_manager.dart';
import 'package:bit_flow/components/settings/setting_components.dart';
import 'package:bit_flow/components/settings/setting_item.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/getx/theme_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsContent extends StatelessWidget {
  const SettingsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final colors = Theme.of(context).colorScheme;
    final compact = Theme.of(context).visualDensity == VisualDensity.compact;
    final labels = ['basicSettings'.tr, 'downloaderSettings'.tr, 'about'.tr];
    const icons = [
      Icons.tune_rounded,
      Icons.downloading_rounded,
      Icons.info_outline_rounded,
    ];

    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Obx(() {
          final selected = status.settingsTab.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: compact ? 4 : 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(compact ? 12 : 16),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        for (int i = 0; i < labels.length; i++) ...[
                          if (i > 0) SizedBox(width: compact ? 4 : 6),
                          Semantics(
                            selected: i == selected,
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                backgroundColor: i == selected
                                    ? colors.primary.withValues(alpha: .13)
                                    : Colors.transparent,
                                foregroundColor: i == selected
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 10 : 12,
                                ),
                              ),
                              icon: Icon(icons[i], size: 16),
                              label: Text(labels[i]),
                              onPressed: () => status.settingsTab.value = i,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: compact ? 10 : 14),
              Expanded(
                child: switch (selected) {
                  1 => const DownloaderSettings(),
                  2 => const _AboutSettings(),
                  _ => const _BasicSettings(),
                },
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _BasicSettings extends StatelessWidget {
  const _BasicSettings();

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StoreGet>();
    final status = Get.find<StatusGet>();
    final theme = Get.find<ThemeGet>();
    final compact = Theme.of(context).visualDensity == VisualDensity.compact;
    final colors = Theme.of(context).colorScheme;
    final mobile = !isDesktop();

    Widget orderRow(bool active) {
      return SettingRow(
        label: (active ? 'active' : 'finished').tr,
        child: _ChoiceMenu<OrderTypes>(
          value: active
              ? store.defaultActiveOrder.value
              : store.defaultFinishOrder.value,
          choices: OrderTypes.values,
          label: orderToString,
          onSelected: (value) {
            final order = active
                ? store.defaultActiveOrder
                : store.defaultFinishOrder;
            order.value = value;
            store.prefs.setInt(
              active ? 'defaultActiveOrder' : 'defaultFinishOrder',
              value.index,
            );
          },
        ),
      );
    }

    return Obx(
      () => SettingsScroll(
        children: [
          SettingsSection(
            title: 'taskPreferences'.tr,
            icon: Icons.downloading_rounded,
            children: [
              SettingRow(
                label: 'updateFrequency'.tr,
                child: TextButton.icon(
                  onPressed: () async {
                    final previous = store.freq.value;
                    await store.showFreqDialog(context);
                    if (store.freq.value != previous) {
                      Get.find<FuncsService>().reLoadService();
                    }
                  },
                  icon: const Icon(Icons.timer_outlined, size: 16),
                  label: Text('${store.freq.value} ${'ms'.tr}'),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (mobile)
                    Padding(
                      padding: EdgeInsets.only(
                        top: compact ? 6 : 8,
                        bottom: compact ? 2 : 4,
                      ),
                      child: Text(
                        'defaultTaskOrder'.tr,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  orderRow(true),
                  Divider(
                    height: 1,
                    color: colors.outlineVariant.withValues(alpha: .45),
                  ),
                  orderRow(false),
                ],
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 14),
          SettingsSection(
            title: 'appearance'.tr,
            icon: Icons.palette_outlined,
            children: [
              SettingRow(
                label: 'themeColor'.tr,
                child: Wrap(
                  children: [
                    for (
                      int index = 0;
                      index < ThemeGet.accents.length;
                      index++
                    )
                      _AccentSwatch(
                        color: ThemeGet.accents[index],
                        label: ThemeGet.accentNames[index].tr,
                        selected: theme.accentIndex.value == index,
                        onTap: () => theme.setAccent(index),
                      ),
                  ],
                ),
              ),
              SettingRow(
                label: 'darkMode'.tr,
                child: _ChoiceMenu<ThemeMode>(
                  value: theme.mode,
                  choices: const [
                    ThemeMode.light,
                    ThemeMode.dark,
                    ThemeMode.system,
                  ],
                  label: (mode) =>
                      (mode == ThemeMode.system ? 'auto' : mode.name).tr,
                  onSelected: theme.setMode,
                ),
              ),
              SettingRow(
                label: 'language'.tr,
                child: _ChoiceMenu<Locale>(
                  value: status.lang.value.locale,
                  choices: supportedLocales.map((item) => item.locale).toList(),
                  label: (locale) => supportedLocales
                      .firstWhere((item) => item.locale == locale)
                      .name,
                  onSelected: (locale) => status.changeLanguage(
                    supportedLocales.indexWhere(
                      (item) => item.locale == locale,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 14),
          SettingsSection(
            title: 'downloadSerevr'.tr,
            icon: Icons.dns_outlined,
            children: [
              SettingRow(
                label: 'downloadSerevr'.tr,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(side: BorderSide.none),
                  onPressed: () => showServerManager(context),
                  icon: const Icon(Icons.settings_outlined, size: 17),
                  label: Text('edit'.tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutSettings extends StatefulWidget {
  const _AboutSettings();

  @override
  State<_AboutSettings> createState() => _AboutSettingsState();
}

class _AboutSettingsState extends State<_AboutSettings> {
  late final Future<PackageInfo> packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: packageInfo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox.square(
              dimension: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          );
        }
        if (snapshot.hasError || snapshot.data == null) {
          return const SizedBox.shrink();
        }
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: colors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: colors.outlineVariant.withValues(alpha: .55),
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: AboutContent(version: 'v${snapshot.data!.version}'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChoiceMenu<T> extends StatelessWidget {
  const _ChoiceMenu({
    required this.value,
    required this.choices,
    required this.label,
    required this.onSelected,
  });
  final T value;
  final List<T> choices;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: .65)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.expand_more_rounded, size: 19),
          style: Theme.of(context).textTheme.bodyMedium,
          value: value,
          items: [
            for (final item in choices)
              DropdownMenuItem<T>(value: item, child: Text(label(item))),
          ],
          onChanged: (item) {
            if (item != null) onSelected(item);
          },
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 20,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Container(
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
