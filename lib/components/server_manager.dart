import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> showServerManager(BuildContext context) async {
  if (!isDesktop()) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) =>
          FractionallySizedBox(heightFactor: .82, child: const ServerManager()),
    );
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (context) => const AlertDialog(
      content: SizedBox(width: 560, height: 480, child: ServerManager()),
    ),
  );
}

enum _ServerAction { setDefault, edit, delete }

class ServerManager extends StatelessWidget {
  const ServerManager({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StoreGet>();
    final colors = Theme.of(context).colorScheme;
    final mobile = !isDesktop();
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(mobile ? 16 : 4, 0, mobile ? 16 : 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'downloadSerevr'.tr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'addDownloader'.tr,
                onPressed: () => addStore(context),
                icon: const Icon(Icons.add_rounded),
              ),
              IconButton(
                tooltip: 'close'.tr,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (store.servers.isEmpty) {
              return Center(child: Text('noServers'.tr));
            }
            return ListView.separated(
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: store.servers.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: .55),
              ),
              itemBuilder: (context, index) => _ServerTile(
                key: ValueKey(store.servers[index]),
                item: store.servers[index],
                index: index,
                horizontalPadding: mobile ? 16 : 4,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ServerTile extends StatelessWidget {
  const _ServerTile({
    super.key,
    required this.item,
    required this.index,
    required this.horizontalPadding,
  });

  final StoreItem item;
  final int index;
  final double horizontalPadding;

  List<PopupMenuEntry<_ServerAction>> _menuItems(bool isDefault) => [
    if (!isDefault)
      PopupMenuItem(
        height: 40,
        value: _ServerAction.setDefault,
        child: Text('setDefault'.tr),
      ),
    PopupMenuItem(
      height: 40,
      value: _ServerAction.edit, 
      child: Text('edit'.tr)
    ),
    PopupMenuItem(
      height: 40,
      value: _ServerAction.delete,
      child: Text(
        'delete'.tr,
        style: TextStyle(color: Get.theme.colorScheme.error),
      ),
    ),
  ];

  void _runAction(BuildContext context, _ServerAction action) {
    final store = Get.find<StoreGet>();
    final position = store.servers.indexOf(item);
    if (position < 0) return;
    switch (action) {
      case _ServerAction.setDefault:
        store.setStar(position);
      case _ServerAction.edit:
        editStore(context, item);
      case _ServerAction.delete:
        store.delStore(context, position);
    }
  }

  Future<void> _showContextMenu(
    BuildContext context,
    Offset globalPosition,
    bool isDefault,
  ) async {
    final action = await showMenu<_ServerAction>(
      context: context,
      position: RelativeRect.fromLTRB(
        globalPosition.dx,
        globalPosition.dy,
        globalPosition.dx,
        globalPosition.dy,
      ),
      items: _menuItems(isDefault),
    );
    if (action != null && context.mounted) _runAction(context, action);
  }

  @override
  Widget build(BuildContext context) {
    final store = Get.find<StoreGet>();
    final colors = Theme.of(context).colorScheme;
    return Obx(() {
      final isCurrent = index == store.statusGet.sevrerIndex.value;
      final isDefault = index == store.starIndex.value;
      return MouseRegion(
        cursor: SystemMouseCursors.basic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onSecondaryTapDown: (details) =>
              _showContextMenu(context, details.globalPosition, isDefault),
          child: ListTile(
            mouseCursor: SystemMouseCursors.basic,
            contentPadding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 2,
            ),
            leading: Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: isCurrent
                    ? colors.primary.withValues(alpha: .1)
                    : colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.dns_outlined,
                size: 20,
                color: isCurrent ? colors.primary : colors.onSurfaceVariant,
              ),
            ),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (isDefault)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: Tooltip(
                      message: 'defaultServer'.tr,
                      child: Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: colors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Text(
              '${Get.find<FuncsService>().convertType(item.type)}  ·  ${item.url}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => store.statusGet.sevrerIndex.value = index,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCurrent)
                  Tooltip(
                    message: 'currentServer'.tr,
                    child: Icon(
                      Icons.check_rounded,
                      size: 19,
                      color: colors.primary,
                    ),
                  ),
                PopupMenuButton<_ServerAction>(
                  icon: const Icon(Icons.more_horiz_rounded),
                  onSelected: (action) => _runAction(context, action),
                  itemBuilder: (context) => _menuItems(isDefault),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
