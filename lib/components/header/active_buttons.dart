import 'package:bit_flow/components/add_store.dart';
import 'package:bit_flow/components/dialogs.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

bool _isDownloadLink(String value) =>
    value.startsWith('http://') ||
    value.startsWith('https://') ||
    value.startsWith('magnet:?xt=urn:btih:');

Future<void> addTaskDialog(BuildContext context) async {
  if (Get.find<StoreGet>().servers.isEmpty) {
    await addStore(context);
    return;
  }
  await showDialog(context: context, builder: (_) => const _AddTaskDialog());
}

class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog();

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final link = TextEditingController();
  final inputFocus = FocusNode();
  final funcs = Get.find<FuncsService>();

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    try {
      final text = (await Clipboard.getData(
        Clipboard.kTextPlain,
      ))?.text?.trim();
      if (mounted &&
          link.text.isEmpty &&
          text != null &&
          _isDownloadLink(text)) {
        link.text = text;
      }
    } on PlatformException {
      // Clipboard access is optional.
    }
  }

  @override
  void dispose() {
    inputFocus.dispose();
    link.dispose();
    super.dispose();
  }

  void submit() {
    final links = link.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (links.isEmpty || !links.every(_isDownloadLink)) {
      showErrWarnDialog(context, 'addTaskFail'.tr, 'invalidLink'.tr);
      return;
    }
    funcs.addTaskHandler(links.join('\n'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): submit,
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): submit,
      },
      child: AlertDialog(
        scrollable: true,
        title: Text('addTask'.tr),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: link,
                focusNode: inputFocus,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'https://…\nmagnet:?xt=urn:btih:…',
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'multiTaskTip'.tr,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.file_open_outlined, size: 17),
            label: Text('fromTorrent'.tr),
            onPressed: () async {
              final result = await FilePicker.platform.pickFiles(
                type: FileType.custom,
                allowedExtensions: ['torrent'],
              );
              final path = result?.files.single.path;
              if (path != null && context.mounted) {
                Navigator.pop(context);
                await funcs.addTorrentTaskHandler(path);
              }
            },
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr),
          ),
          FilledButton(onPressed: submit, child: Text('add'.tr)),
        ],
      ),
    );
  }
}
