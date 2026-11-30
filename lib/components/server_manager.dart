import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> showServerManager(BuildContext context) async {
  if (MediaQuery.sizeOf(context).width < 600) {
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
    return Obx(
      () => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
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
              ],
            ),
          ),
          Expanded(
            child: store.servers.isEmpty
                ? Center(child: Text('noServers'.tr))
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: store.servers.length,
                    separatorBuilder: (context, index) => Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: .55),
                    ),
                    itemBuilder: (context, index) {
                      final item = store.servers[index];
                      final isCurrent =
                          index == store.statusGet.sevrerIndex.value;
                      final isDefault = index == store.starIndex.value;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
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
                            color: isCurrent
                                ? colors.primary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (isDefault)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 6,
                                ),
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
                              onSelected: (action) {
                                final position = store.servers.indexOf(item);
                                if (position == -1) return;
                                switch (action) {
                                  case _ServerAction.setDefault:
                                    store.setStar(position);
                                  case _ServerAction.edit:
                                    editStore(context, item);
                                  case _ServerAction.delete:
                                    store.delStore(context, position);
                                }
                              },
                              itemBuilder: (context) => [
                                if (!isDefault)
                                  PopupMenuItem(
                                    value: _ServerAction.setDefault,
                                    child: Text('setDefault'.tr),
                                  ),
                                PopupMenuItem(
                                  value: _ServerAction.edit,
                                  child: Text('edit'.tr),
                                ),
                                PopupMenuItem(
                                  value: _ServerAction.delete,
                                  child: Text(
                                    'delete'.tr,
                                    style: TextStyle(color: colors.error),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
