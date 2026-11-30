import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/components/task_components/task_row.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TaskList extends StatelessWidget {
  const TaskList({super.key, required this.finished, this.mobile = false});

  final bool finished;
  final bool mobile;

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final store = Get.find<StoreGet>();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: mobile
          ? const EdgeInsets.fromLTRB(10, 4, 10, 0)
          : EdgeInsets.zero,
      child: Material(
        color: scheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(mobile ? 16 : 20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .55)),
        ),
        child: Obx(() {
          if (store.currentServer == null) {
            return _EmptyQueue(finished: finished, noServer: true);
          }
          if (!status.loadOk.value) {
            return const Center(
              child: SizedBox.square(
                dimension: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            );
          }
          final tasks = (finished ? status.finishedTask : status.activeTasks)
              .toList(growable: false);
          if (tasks.isEmpty) {
            return _EmptyQueue(finished: finished, noServer: false);
          }
          return ListView.separated(
            key: PageStorageKey((status.sevrerIndex.value, finished)),
            padding: EdgeInsets.only(top: 2, bottom: mobile ? 150 : 6),
            itemCount: tasks.length,
            itemBuilder: (context, index) => TaskRow(
              key: ValueKey(tasks[index].id),
              item: tasks[index],
              mobile: mobile,
              finished: finished,
            ),
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              indent: mobile ? 59 : 78,
              endIndent: mobile ? 14 : 18,
              color: scheme.outlineVariant.withValues(alpha: .44),
            ),
          );
        }),
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({required this.finished, required this.noServer});
  final bool finished;
  final bool noServer;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: 156,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 94,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            colors.primary.withValues(alpha: .11),
                            colors.primary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      left: 40,
                      child: Transform.rotate(
                        angle: -.18,
                        child: Container(
                          width: 66,
                          height: 62,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colors.primary.withValues(alpha: .22),
                            ),
                            color: Color.alphaBlend(
                              colors.primary.withValues(alpha: .08),
                              colors.surface,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 24,
                      left: 52,
                      child: Transform.rotate(
                        angle: .06,
                        child: Container(
                          width: 68,
                          height: 62,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            border: Border.all(
                              color: colors.primary.withValues(alpha: .32),
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            noServer
                                ? Icons.dns_outlined
                                : finished
                                ? Icons.done_all_rounded
                                : Icons.file_download_outlined,
                            size: 32,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              (noServer
                      ? 'noServers'
                      : finished
                      ? 'noFinishedTasks'
                      : 'noActiveTasks')
                  .tr,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (noServer) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => addStore(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text('addDownloader'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
