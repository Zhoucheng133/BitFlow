import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/components/server_manager.dart';
import 'package:bit_flow/components/sidebar/sidebar_components.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:flutter/material.dart';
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

    return Stack(
      fit: StackFit.expand,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: 212,
            width: double.infinity,
            child: CustomPaint(painter: _SidebarWaves(colors.primary)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border.all(color: colors.outlineVariant),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.move_to_inbox_rounded,
                      color: colors.primary,
                      size: 22,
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
              const SizedBox(height: 16),
              Obx(() {
                if (store.servers.isEmpty) {
                  return OutlinedButton.icon(
                    onPressed: () => addStore(context),
                    icon: const Icon(Icons.add, size: 17),
                    label: Text('addDownloader'.tr),
                  );
                }
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: colors.surface.withAlpha(205),
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(12),
                      icon: Icon(
                        Icons.unfold_more_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                      value: status.sevrerIndex.value,
                      items: [
                        for (
                          var index = 0;
                          index < store.servers.length;
                          index++
                        )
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
        ),
      ],
    );
  }
}

class _SidebarWaves extends CustomPainter {
  final Color color;
  const _SidebarWaves(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint();
    for (var layer = 0; layer < 3; layer++) {
      final y = h * (.13 + layer * .16);
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(w * .5, y - 12, w * .57, y + h * .47, w, y + h * .47)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      paint.color = color.withAlpha(8 + layer * 4);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_SidebarWaves oldDelegate) => oldDelegate.color != color;
}
