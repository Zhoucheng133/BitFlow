import 'package:bit_flow/components/dropdown.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void> addStore(BuildContext context) => _openServerEditor(context);

Future<void> editStore(BuildContext context, StoreItem item) =>
    _openServerEditor(context, item: item);

Future<void> _openServerEditor(BuildContext context, {StoreItem? item}) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ServerEditor(item: item),
    );

class _ServerEditor extends StatefulWidget {
  const _ServerEditor({this.item});

  final StoreItem? item;

  @override
  State<_ServerEditor> createState() => _ServerEditorState();
}

class _ServerEditorState extends State<_ServerEditor> {
  final store = Get.find<StoreGet>();
  final form = GlobalKey<FormState>();
  late StoreType type;
  late TextEditingController name, url, username, password;
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    type = item?.type ?? StoreType.aria;
    name = TextEditingController(text: item?.name);
    url = TextEditingController(text: item?.url);
    username = TextEditingController(text: item?.username);
    password = TextEditingController(text: item?.password);
  }

  @override
  void dispose() {
    name.dispose();
    url.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  String get exampleUrl => switch (type) {
    StoreType.aria => 'http://localhost:6800/jsonrpc',
    StoreType.transmission => 'http://localhost:9091/transmission/rpc',
    StoreType.qbit => 'http://localhost:8080',
  };

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    final rawUrl = url.text.trim();
    var uri = Uri.parse(rawUrl);
    if (type != StoreType.qbit &&
        uri.path.isEmpty &&
        rawUrl != widget.item?.url) {
      uri = uri.replace(path: Uri.parse(exampleUrl).path);
    }
    final endpoint = type == StoreType.qbit
        ? uri.toString().replaceFirst(RegExp(r'/+$'), '')
        : uri.toString();
    final item = StoreItem(
      name.text.trim(),
      type,
      endpoint,
      type == StoreType.aria ? null : username.text,
      password.text,
    );
    try {
      final valid = await item.checkItem().timeout(
        const Duration(seconds: 8),
        onTimeout: () => false,
      );
      if (!mounted) return;
      if (!valid) {
        setState(() => error = 'checkDownloader'.tr);
        return;
      }
      await store.saveServer(item, original: widget.item);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => error = 'err'.tr);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text((widget.item == null ? 'addDownloader' : 'editServer').tr),
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        content: SizedBox(
          width: 384,
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                CustomDropdownButtonFormField<StoreType>(
                  isExpanded: true,
                  initialValue: type,
                  customHeight: 40,
                  borderRadius: BorderRadius.circular(12),
                  decoration: InputDecoration(labelText: 'type'.tr),
                  items: StoreType.values
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(
                            Get.find<FuncsService>().convertType(value),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: busy
                      ? null
                      : (value) => setState(() => type = value!),
                ),
                TextFormField(
                  controller: name,
                  enabled: !busy,
                  decoration: InputDecoration(labelText: 'name'.tr),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final valueName = value?.trim() ?? '';
                    if (valueName.isEmpty) return 'invalidServerName'.tr;
                    if (store.servers.any(
                      (s) => s != widget.item && s.name == valueName,
                    )) {
                      return 'duplicateName'.tr;
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: url,
                  enabled: !busy,
                  autocorrect: false,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'URL'.tr,
                    hintText: exampleUrl,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  validator: (value) {
                    final uri = Uri.tryParse(value?.trim() ?? '');
                    return uri != null &&
                            (uri.scheme == 'http' || uri.scheme == 'https') &&
                            uri.host.isNotEmpty
                        ? null
                        : 'invalidServerUrl'.tr;
                  },
                ),
                if (type != StoreType.aria)
                  TextFormField(
                    controller: username,
                    enabled: !busy,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: 'username'.tr),
                  ),
                TextFormField(
                  controller: password,
                  enabled: !busy,
                  obscureText: true,
                  decoration: InputDecoration(labelText: 'password'.tr),
                  onFieldSubmitted: (_) => save(),
                ),
                if (error != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(error!, style: TextStyle(color: colors.error)),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(context),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            onPressed: busy ? null : save,
            child: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text((widget.item == null ? 'add' : 'save').tr),
          ),
        ],
      ),
    );
  }
}
