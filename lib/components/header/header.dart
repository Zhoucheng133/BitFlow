import 'package:bit_flow/components/header/active_buttons.dart';
import 'package:bit_flow/components/header/header_button_item.dart';
import 'package:bit_flow/components/header/header_funcs.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:bit_flow/types/task_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Header extends StatelessWidget {
  final String name;
  final Pages page;
  const Header({super.key, required this.name, required this.page});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final status = Get.find<StatusGet>();
    final active = page == Pages.active;
    final title = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 18,
          width: 3,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 21,
              height: 1.2,
              fontWeight: FontWeight.bold,
              letterSpacing: -.6,
            ),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: page == Pages.settings
          ? Align(alignment: Alignment.centerLeft, child: title)
          : LayoutBuilder(
              builder: (context, constraints) {
                final info = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    const SizedBox(height: 5),
                    Obx(() {
                      final tasks = active
                          ? status.activeTasks
                          : status.finishedTask;
                      final count = 'taskCount'.trParams({
                        'count': '${tasks.length}',
                      });
                      final running = tasks
                          .where((t) => t.status == TaskStatus.download)
                          .length;
                      return Text(
                        active && running > 0
                            ? "$count  ·  ${'runningCount'.trParams({'count': '$running'})}"
                            : count,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.onSurfaceVariant,
                        ),
                      );
                    }),
                  ],
                );
                return Row(
                  children: [
                    Flexible(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: info,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 5,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _TaskControls(
                          page: page,
                          compact: constraints.maxWidth < 805,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _TaskControls extends StatelessWidget {
  final Pages page;
  final bool compact;
  const _TaskControls({required this.page, required this.compact});

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final funcs = Get.find<FuncsService>();
    final active = page == Pages.active;
    return Obx(() {
      final tasks = active ? status.activeTasks : status.finishedTask;
      final selecting = status.selectMode.value;
      final selected = status.selectList;
      Widget action(
        String label,
        IconData icon,
        VoidCallback? callback, {
        bool primary = false,
      }) => HeaderButtonItem(
        label: label.tr,
        icon: icon,
        onPressed: callback,
        primary: primary,
        compact: compact || selecting,
      );
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (active && !selecting)
            action(
              'addTask',
              Icons.add_rounded,
              Get.find<StoreGet>().servers.isEmpty
                  ? null
                  : () => addTaskDialog(context),
              primary: true,
            ),
          action(
            selecting ? 'unselect' : 'select',
            selecting ? Icons.close : Icons.checklist_rounded,
            selecting || tasks.isNotEmpty
                ? () => status.selectMode.value = !selecting
                : null,
          ),
          if (selecting)
            action('selectAll', Icons.select_all_rounded, () {
              if (selected.length == tasks.length) {
                selected.clear();
              } else {
                selected.assignAll(tasks);
              }
            }),
          if (active && !selecting) ...[
            action(
              'pauseAll',
              Icons.pause_rounded,
              tasks.isEmpty ? null : () => funcs.pauseAll(context),
            ),
            action(
              'resumeAll',
              Icons.play_arrow_rounded,
              tasks.isEmpty ? null : () => funcs.continueAll(context),
            ),
          ],
          if (active && selecting) ...[
            action(
              'pause',
              Icons.pause_rounded,
              selected.isEmpty ? null : () => funcs.multiPause(context),
            ),
            action(
              'resume',
              Icons.play_arrow_rounded,
              selected.isEmpty ? null : () => funcs.multiContinue(context),
            ),
          ],
          if (selecting)
            action(
              'delete',
              Icons.delete_outline,
              selected.isEmpty ? null : () => funcs.delSelected(context, page),
            ),
          if (!active && selecting)
            action(
              'redownload',
              Icons.refresh,
              selected.isEmpty ? null : () => funcs.reDownloadSelected(context),
            ),
          if (!active && !selecting)
            action(
              'clearFinished',
              Icons.delete_sweep_outlined,
              tasks.isEmpty ? null : () => funcs.delAllFinishedTasks(context),
            ),
          SortButton(page: page),
        ],
      );
    });
  }
}
