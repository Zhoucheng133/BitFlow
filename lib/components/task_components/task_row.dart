import 'package:bit_flow/components/task_components/file_type_icon.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/types/task_item.dart';
import 'package:clipboard/clipboard.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum _TaskAction {
  pause('pause', Icons.pause_rounded),
  resume('resume', Icons.play_arrow_rounded),
  info('taskInfo', Icons.info_outline_rounded),
  files('fileList', Icons.folder_open_rounded),
  copy('copyLink', Icons.link_rounded),
  redownload('redownload', Icons.refresh_rounded),
  delete('delete', Icons.delete_outline_rounded);

  const _TaskAction(this.label, this.icon);
  final String label;
  final IconData icon;
}

({String label, IconData symbol, Color tint}) _statusInfo(
  BuildContext context,
  TaskItem item,
  bool finished,
) {
  final colors = Theme.of(context).colorScheme;
  final percent = item.calPercent();
  final hasError =
      item.errorCode != null &&
      item.errorCode!.isNotEmpty &&
      item.errorCode != '0';
  final stopped = finished && (item.isStopped || (!hasError && percent < 1));
  final positive = colors.brightness == Brightness.dark
      ? const Color(0xff80c7a8)
      : const Color(0xff347b61);
  return switch (item.status) {
    _ when stopped => (
      label: 'stopped'.tr,
      symbol: Icons.stop_circle_outlined,
      tint: colors.onSurfaceVariant,
    ),
    _ when hasError => (
      label: 'err'.tr,
      symbol: Icons.error_outline_rounded,
      tint: colors.error,
    ),
    _ when finished => (
      label: 'finished'.tr,
      symbol: Icons.check_circle_outline_rounded,
      tint: positive,
    ),
    TaskStatus.download => (
      label: 'downloading'.tr,
      symbol: Icons.arrow_downward_rounded,
      tint: colors.primary,
    ),
    TaskStatus.seeding => (
      label: 'seeding'.tr,
      symbol: Icons.arrow_upward_rounded,
      tint: positive,
    ),
    TaskStatus.pause => (
      label: 'paused'.tr,
      symbol: Icons.pause_circle_outline_rounded,
      tint: colors.onSurfaceVariant,
    ),
    _ => (
      label: 'waiting'.tr,
      symbol: Icons.schedule_rounded,
      tint: colors.onSurfaceVariant,
    ),
  };
}

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.item,
    required this.mobile,
    required this.finished,
  });

  final TaskItem item;
  final bool mobile;
  final bool finished;

  List<_TaskAction> get _actions => [
    if (!finished && item.status != TaskStatus.pause) _TaskAction.pause,
    if (!finished && item.status != TaskStatus.download) _TaskAction.resume,
    _TaskAction.info,
    _TaskAction.files,
    _TaskAction.copy,
    if (finished) _TaskAction.redownload,
    _TaskAction.delete,
  ];

  Future<void> _run(BuildContext context, _TaskAction action) async {
    switch (action) {
      case _TaskAction.pause:
        await item.pauseTask();
      case _TaskAction.resume:
        await item.continueTask();
      case _TaskAction.info:
        await item.showTaskInfo(context);
      case _TaskAction.files:
        await item.showFiles(context);
      case _TaskAction.copy:
        await FlutterClipboard.copy(item.link);
      case _TaskAction.redownload:
        await item.reDownload(context);
      case _TaskAction.delete:
        await item.delTask(context);
    }
  }

  List<PopupMenuEntry<_TaskAction>> _menuItems(BuildContext context) => [
    for (final action in _actions)
      PopupMenuItem(
        height: 40,
        value: action,
        child: Row(
          children: [
            Icon(action.icon, size: 18),
            const SizedBox(width: 12),
            Text(action.label.tr),
          ],
        ),
      ),
  ];

  Future<void> _showMenu(BuildContext context, TapDownDetails details) async {
    final tapPosition = details.globalPosition;
    final action = await showMenu<_TaskAction>(
      context: context,
      position: RelativeRect.fromLTRB(
        tapPosition.dx,
        tapPosition.dy,
        tapPosition.dx,
        tapPosition.dy,
      ),
      items: _menuItems(context),
    );
    if (action != null && context.mounted) await _run(context, action);
  }

  Future<void> _showSheet(BuildContext context) async {
    final action = await showModalBottomSheet<_TaskAction>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: FileTypeIcon(
                item.name,
                size: 36,
                folder: item.files.length > 1,
              ),
              title: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(item.statusToText(item.status)),
            ),
            const Divider(),
            for (final action in _actions)
              ListTile(
                leading: Icon(action.icon, size: 20),
                title: Text(action.label.tr),
                onTap: () => Navigator.pop(sheetContext, action),
              ),
          ],
        ),
      ),
    );
    if (action != null && context.mounted) await _run(context, action);
  }

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final colors = Theme.of(context).colorScheme;
    final iconSize = mobile ? 34.0 : 40.0;
    void toggle() {
      if (!status.selectList.remove(item)) status.selectList.add(item);
    }

    return Obx(() {
      final selecting = status.selectMode.value;
      final selected = selecting && status.selectList.contains(item);
      return Material(
        color: selected
            ? colors.primary.withValues(alpha: .08)
            : Colors.transparent,
        child: InkWell(
          onTap: selecting
              ? toggle
              : () => mobile ? _showSheet(context) : item.showTaskInfo(context),
          onSecondaryTapDown: mobile
              ? null
              : (details) => _showMenu(context, details),
          onLongPress: mobile
              ? () {
                  status.selectMode.value = true;
                  if (!status.selectList.contains(item)) {
                    status.selectList.add(item);
                  }
                }
              : null,
          child: Padding(
            padding: .only(
              left: 14,
              right: 14 + MediaQuery.of(context).padding.right,
              top: mobile ? 13 : 10,
              bottom: mobile ? 13 : 10,
            ),
            child: Row(
              children: [
                if (selecting)
                  SizedBox(
                    width: iconSize,
                    child: Checkbox(
                      value: selected,
                      onChanged: (_) => toggle(),
                    ),
                  )
                else
                  FileTypeIcon(
                    item.name,
                    size: iconSize,
                    folder: item.files.length > 1,
                  ),
                SizedBox(width: mobile ? 11 : 12),
                Expanded(
                  child: _TaskDetails(
                    item: item,
                    finished: finished,
                    mobile: mobile,
                    showStatus: mobile || !finished || selecting,
                  ),
                ),
                if (!mobile && !finished && item.status == TaskStatus.wait)
                  _WaitingStatus()
                else if (!mobile && finished && !selecting) ...[
                  const SizedBox(width: 12),
                  _TaskStatusLabel(item: item, finished: finished),
                ] else if (!mobile && !finished && !selecting) ...[
                  const SizedBox(width: 12),
                  IconButton(
                    iconSize: 16,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surfaceContainerLow,
                    ),
                    tooltip: item.status == TaskStatus.pause
                        ? 'resume'.tr
                        : 'pause'.tr,
                    onPressed: item.status == TaskStatus.pause
                        ? item.continueTask
                        : item.pauseTask,
                    icon: Icon(
                      item.status == TaskStatus.pause
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _WaitingStatus extends StatelessWidget {
  const _WaitingStatus();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 16,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            'waiting'.tr,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _TaskStatusLabel extends StatelessWidget {
  const _TaskStatusLabel({required this.item, required this.finished});

  final TaskItem item;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final info = _statusInfo(context, item, finished);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(info.symbol, size: 14, color: info.tint),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(
            info.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: info.tint,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskDetails extends StatelessWidget {
  const _TaskDetails({
    required this.item,
    required this.finished,
    required this.mobile,
    required this.showStatus,
  });
  final TaskItem item;
  final bool finished;
  final bool mobile;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final percent = item.calPercent();
    final hasError =
        item.errorCode != null &&
        item.errorCode!.isNotEmpty &&
        item.errorCode != '0';
    final transferring =
        item.status == TaskStatus.download || item.status == TaskStatus.seeding;
    final complete = finished && percent == 1 && !hasError && !item.isStopped;
    final info = _statusInfo(context, item, finished);
    final label = info.label;
    final symbol = info.symbol;
    final tint = info.tint;

    final sizeText =
        complete ||
            item.size <= 0 ||
            item.completeBytes == 0 ||
            item.status == TaskStatus.seeding
        ? item.sizeString(item.size)
        : '${item.sizeString(item.completeBytes)} / ${item.sizeString(item.size)}';
    final meta = TextStyle(
      fontSize: 11.5,
      color: colors.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final detail = finished
        ? item.addTimeGet()
        : item.status == TaskStatus.download
        ? item.calTime()
        : null;
    // 已完成任务的时间紧跟在大小后面，用「·」隔开。
    final sizeLine = finished && detail != null
        ? '$sizeText  ·  $detail'
        : sizeText;
    final trailingDetail = finished ? null : detail;
    final rates = <String>[
      if (!finished && transferring && !hasError && item.downloadSpeed > 0)
        '↓ ${item.sizeString(item.downloadSpeed, useSpeed: true)}',
      if (!finished && transferring && !hasError && item.uploadSpeed > 0)
        '↑ ${item.sizeString(item.uploadSpeed, useSpeed: true)}',
    ];
    final waitingOnDesktop =
        !mobile && !finished && item.status == TaskStatus.wait;
    final showInlineStatus = showStatus && !waitingOnDesktop;
    // 下载中但速度为 0 时，状态文字与有速度时的文字颜色保持一致。
    final idleDownloading =
        !finished &&
        !hasError &&
        item.status == TaskStatus.download &&
        item.downloadSpeed <= 0 &&
        item.uploadSpeed <= 0;
    final statusTint = idleDownloading ? colors.onSurface : tint;
    final showProgress =
        !complete &&
        item.status != TaskStatus.seeding &&
        (item.status == TaskStatus.download || item.completeBytes > 0);
    final statusLine = rates.isEmpty
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(symbol, size: 14, color: statusTint),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: meta.copyWith(color: statusTint),
                ),
              ),
            ],
          )
        : Text(
            rates.join('   '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: meta.copyWith(color: colors.onSurface),
          );
    final title = Tooltip(
      message: item.name,
      waitDuration: const Duration(milliseconds: 700),
      // Mobile reserves long press for selection.
      triggerMode: mobile
          ? TooltipTriggerMode.manual
          : TooltipTriggerMode.longPress,
      child: Text(
        item.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: colors.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 220;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: title),
                if (!compact && showInlineStatus) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .46,
                    ),
                    child: statusLine,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    sizeLine,
                    style: meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if ((compact && showInlineStatus) ||
                    trailingDetail != null) ...[
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .54,
                    ),
                    child: compact && showInlineStatus
                        ? statusLine
                        : Text(
                            trailingDetail!,
                            style: meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ],
              ],
            ),
            if (compact && trailingDetail != null)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  trailingDetail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: meta,
                ),
              ),
            if (showProgress) ...[
              SizedBox(height: mobile ? 7 : 5),
              LinearProgressIndicator(
                value: percent,
                minHeight: 3,
                color: tint,
                backgroundColor: tint.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(3),
                semanticsLabel: label,
                semanticsValue: (percent * 100).round().toString(),
              ),
            ],
          ],
        );
      },
    );
  }
}
