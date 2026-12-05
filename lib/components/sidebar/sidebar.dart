import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/components/dropdown.dart';
import 'package:bit_flow/components/server_manager.dart';
import 'package:bit_flow/components/sidebar/sidebar_components.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final store = Get.find<StoreGet>();
    final colors = Theme.of(context).colorScheme;
    void openServers() {
      showServerManager(context);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: .center,
            children: [
              Padding(
                padding: .only(left: 5),
                child: FaIcon(
                  FontAwesomeIcons.server,
                  color: colors.primary,
                  size: 15,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'downloadSerevr'.tr,
                  maxLines: 2,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    height: 1.2,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'serverSettings'.tr,
                onPressed: openServers,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.settings_outlined,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Obx(() {
            if (store.servers.isEmpty) {
              return TextButton(
                onPressed: () => addStore(context), 
                child: Row(
                  mainAxisSize: .min,
                  spacing: 5,
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .center,
                  children: [
                    const Icon(Icons.add, size: 17),
                    Text('addDownloader'.tr)
                  ],
                )
              );
            }
            return Material(
              color: colors.surface.withAlpha(205),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: colors.outlineVariant),
              ),
              child: DropdownButtonHideUnderline(
                child: CustomDropdownButton<int>(
                  customHeight: 40,
                  isExpanded: true,
                  isDense: true,
                  borderRadius: BorderRadius.circular(12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  focusColor: Colors.transparent,
                  dropdownColor: colors.surface,
                  icon: Icon(
                    Icons.unfold_more_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  value: status.sevrerIndex.value,
                  items: [
                    for (var index = 0; index < store.servers.length; index++)
                      DropdownMenuItem(
                        value: index,
                        child: Text(
                          store.servers[index].name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                  ],
                  onChanged: (index) {
                    if (index != null) status.sevrerIndex.value = index;
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          Obx(
            () => SidebarButton(
              label: 'active'.tr,
              icon: Icons.downloading_rounded,
              count: status.activeTasks.length,
              selected: status.page.value == Pages.active,
              onPressed: () => status.page.value = Pages.active,
            ),
          ),
          const SizedBox(height: 4),
          Obx(
            () => SidebarButton(
              label: 'finished'.tr,
              icon: Icons.download_done_rounded,
              selected: status.page.value == Pages.finish,
              onPressed: () => status.page.value = Pages.finish,
            ),
          ),
          const Spacer(),
          Obx(
            () => SidebarButton(
              label: 'settings'.tr,
              icon: Icons.tune_rounded,
              selected: status.page.value == Pages.settings,
              onPressed: () {
                status.settingsTab.value = 0;
                status.page.value = Pages.settings;
              },
            ),
          ),
        ],
      ),
    );
  }
}
