import 'package:bit_flow/components/server_manager.dart';
import 'package:bit_flow/components/settings/setting_item.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/aria.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:bit_flow/service/qbit.dart';
import 'package:bit_flow/service/trans.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DownloaderSettings extends StatelessWidget {
  const DownloaderSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final store = Get.find<StoreGet>();
    return Obx(() {
      final index = status.sevrerIndex.value;
      if (index < 0 || index >= store.servers.length) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.dns_outlined, size: 36),
              const SizedBox(height: 12),
              Text('noServers'.tr),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showServerManager(context),
                icon: const Icon(Icons.settings_outlined, size: 17),
                label: Text('addDownloader'.tr),
              ),
            ],
          ),
        );
      }
      final server = store.servers[index];
      return _ServerEditor(key: ObjectKey(server), server: server);
    });
  }
}

class _ServerEditor extends StatefulWidget {
  const _ServerEditor({super.key, required this.server});
  final StoreItem server;

  @override
  State<_ServerEditor> createState() => _ServerEditorState();
}

class _ServerEditorState extends State<_ServerEditor> {
  late Future<_ConfigDraft?> config;

  @override
  void initState() {
    super.initState();
    config = _loadConfig(widget.server);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_ConfigDraft?>(
      future: config,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final draft = snapshot.data;
        if (draft == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 32,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text('connectFailed'.tr),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('retry'.tr),
                  onPressed: () =>
                      setState(() => config = _loadConfig(widget.server)),
                ),
              ],
            ),
          );
        }
        return _ConfigEditor(
          draft: draft,
          server: widget.server,
          onSaved: () => setState(() => config = _loadConfig(widget.server)),
        );
      },
    );
  }
}

class _ConfigEditor extends StatefulWidget {
  const _ConfigEditor({
    required this.draft,
    required this.server,
    required this.onSaved,
  });
  final _ConfigDraft draft;
  final StoreItem server;
  final VoidCallback onSaved;

  @override
  State<_ConfigEditor> createState() => _ConfigEditorState();
}

class _ConfigEditorState extends State<_ConfigEditor> {
  final form = GlobalKey<FormState>();
  late final values = Map.of(widget.draft.initial);
  bool dirty = false;
  bool saving = false;
  bool saveFailed = false;

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    form.currentState!.save();
    setState(() {
      saving = true;
      saveFailed = false;
    });
    bool success = false;
    try {
      success = await widget.draft.save(values);
    } catch (_) {
      success = false;
    }
    if (!mounted) return;
    if (success) {
      widget.onSaved();
    } else {
      setState(() {
        saving = false;
        saveFailed = true;
      });
    }
  }

  Widget field(String key, Object initial) {
    final compact = Theme.of(context).visualDensity == VisualDensity.compact;
    if (initial is bool) {
      return SettingRow(
        label: key.tr,
        child: Transform.scale(
          scale: 0.8,
          child: Switch(
            value: values[key] as bool,
            mouseCursor: SystemMouseCursors.basic,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            onChanged: saving
                ? null
                : (value) => setState(() {
                    values[key] = value;
                    dirty = true;
                  }),
          ),
        ),
      );
    }
    const dependsOn = {
      'downloadLimit': 'enableDownloadLimit',
      'uploadLimit': 'enableUploadLimit',
      'seedRatio': 'enableSeedRatio',
      'seedTime': 'enableSeedTime',
    };
    final enabled = values[dependsOn[key]] != false;
    Object? parse(String? input) {
      if (!enabled) return initial;
      if (initial is int) return int.tryParse(input ?? '');
      if (initial is double) {
        final value = double.tryParse(input ?? '');
        return value != null && value.isFinite ? value : null;
      }
      return input ?? '';
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: compact ? 5 : 8),
      child: LayoutBuilder(
        builder: (context, size) {
          final wide = size.maxWidth >= 470;
          final input = TextFormField(
            key: ValueKey(key),
            initialValue: initial.toString(),
            enabled: enabled && !saving,
            style: Theme.of(context).textTheme.bodyMedium,
            decoration: InputDecoration(
              labelText: wide ? null : key.tr,
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(compact ? 8 : 10),
              ),
            ),
            keyboardType: initial is num
                ? TextInputType.numberWithOptions(
                    decimal: initial is double,
                    signed: true,
                  )
                : TextInputType.text,
            onChanged: (_) {
              if (!dirty) setState(() => dirty = true);
            },
            validator: (input) =>
                parse(input) == null ? 'invalidNumber'.tr : null,
            onSaved: (input) => values[key] = parse(input)!,
          );
          if (!wide) return input;
          return Row(
            children: [
              Expanded(child: Text(key.tr)),
              SizedBox(width: compact ? 12 : 16),
              Flexible(
                child: Semantics(label: key.tr, child: input),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = Get.find<FuncsService>().convertType(widget.server.type);
    final compact = Theme.of(context).visualDensity == VisualDensity.compact;
    final mobile = !isDesktop();
    final settings = SettingsSection(
      title: widget.server.name,
      subtitle: type,
      icon: Icons.downloading_rounded,
      children: [
        if (widget.server.type != StoreType.transmission)
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 7 : 9),
            child: Text(
              'sizeTip'.tr,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        for (final option in widget.draft.initial.entries)
          field(option.key, option.value),
      ],
    );

    if (mobile) {
      return Form(
        key: form,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SettingsScroll(children: [settings, const SizedBox(height: 72)]),
            Positioned(
              right: 12,
              bottom: 12,
              child: FloatingActionButton.extended(
                tooltip: 'save'.tr,
                onPressed: dirty && !saving ? save : null,
                icon: saving
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text('save'.tr),
              ),
            ),
            if (saveFailed)
              Positioned(
                left: 12,
                right: 12,
                bottom: 76,
                child: Text(
                  'requestErr'.tr,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: Form(
            key: form,
            child: SettingsScroll(children: [settings]),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
          child: Row(
            children: [
              Expanded(
                child: saveFailed
                    ? Text(
                        'requestErr'.tr,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      )
                    : const SizedBox(),
              ),
              FilledButton.icon(
                onPressed: dirty && !saving ? save : null,
                icon: saving
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: Text('save'.tr),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConfigDraft {
  const _ConfigDraft(this.initial, this.save);
  final Map<String, Object> initial;
  final Future<bool> Function(Map<String, Object>) save;
}

Future<_ConfigDraft?> _loadConfig(StoreItem server) async {
  switch (server.type) {
    case StoreType.aria:
      final service = Get.find<AriaService>();
      final config = await service.getGlobalSettings(server);
      if (config == null) return null;
      return _ConfigDraft(
        {
          'enableOverride': config.allowOverwrite,
          'downloadPath': config.dir,
          'downloadCount': config.maxDownloads,
          'enableDownloadLimit': config.enableDownloadLimit,
          'downloadLimit': config.downloadLimit,
          'enableUploadLimit': config.enableUploadLimit,
          'uploadLimit': config.uploadLimit,
          'enableSeedRatio': config.enableSeedRatio,
          'seedRatio': config.seedRatio,
          'seedTime': config.seedTime,
          'maxConnections': config.maxConnectionPerServer,
          'maxPeerPerTorrent': config.btMaxPeers,
          'port': config.listenPort,
          'enableDht': config.enableDht,
          'enableDht6': config.enableDht6,
          'userAgent': config.userAgent,
        },
        (v) => service.changeGlobalSettings(server, {
          'allow-overwrite': v['enableOverride'].toString(),
          'dir': v['downloadPath'],
          'max-concurrent-downloads': v['downloadCount'].toString(),
          'max-overall-download-limit': v['enableDownloadLimit'] == true
              ? v['downloadLimit'].toString()
              : '0',
          'max-overall-upload-limit': v['enableUploadLimit'] == true
              ? v['uploadLimit'].toString()
              : '0',
          'seed-ratio': v['enableSeedRatio'] == true
              ? v['seedRatio'].toString()
              : '0',
          'seed-time': v['seedTime'].toString(),
          'max-connection-per-server': v['maxConnections'].toString(),
          'bt-max-peers': v['maxPeerPerTorrent'].toString(),
          'listen-port': v['port'].toString(),
          'enable-dht': v['enableDht'].toString(),
          'enable-dht6': v['enableDht6'].toString(),
          'user-agent': v['userAgent'],
        }),
      );

    case StoreType.qbit:
      final service = Get.find<QbitService>();
      final config = await service.getConfig(server);
      if (config == null) return null;
      return _ConfigDraft(
        {
          'downloadPath': config.savePath,
          'maxActiveDownloads': config.maxDownloadCount,
          'maxActiveTorrents': config.maxActiveTasks,
          'maxActiveUploads': config.maxActiveUploads,
          'enableSeedTime': config.seedTimeEnable,
          'seedTime': config.seedTime,
          'enableSeedRatio': config.ratioEnable,
          'seedRatio': config.seedRatio,
          'downloadLimit': config.downloadLimit,
          'uploadLimit': config.uploadLimit,
          'port': config.listenPort,
          'maxConnections': config.maxConns,
          'maxPeerPerTorrent': config.maxConnsPerTorrent,
          'enableDht': config.dhtEnabled,
          'enableLpd': config.lpdEnabled,
          'enablePex': config.pexEnabled,
        },
        (v) => service.saveConfig(
          server,
          config,
          QbitConfig(
            savePath: v['downloadPath'] as String,
            maxDownloadCount: v['maxActiveDownloads'] as int,
            maxActiveTasks: v['maxActiveTorrents'] as int,
            maxActiveUploads: v['maxActiveUploads'] as int,
            seedTimeEnable: v['enableSeedTime'] as bool,
            seedTime: v['seedTime'] as int,
            ratioEnable: v['enableSeedRatio'] as bool,
            seedRatio: v['seedRatio'] as double,
            downloadLimit: v['downloadLimit'] as int,
            uploadLimit: v['uploadLimit'] as int,
            listenPort: v['port'] as int,
            maxConns: v['maxConnections'] as int,
            maxConnsPerTorrent: v['maxPeerPerTorrent'] as int,
            dhtEnabled: v['enableDht'] as bool,
            lpdEnabled: v['enableLpd'] as bool,
            pexEnabled: v['enablePex'] as bool,
            upnpEnabled: config.upnpEnabled,
          ),
        ),
      );

    case StoreType.transmission:
      final service = Get.find<TransmissionService>();
      final config = await service.getConfig(server);
      if (config == null) return null;
      return _ConfigDraft(
        {
          'downloadPath': config.dir,
          'downloadCount': config.maxDownloadCount,
          'seedCount': config.maxSeedCount,
          'enableSeedRatio': config.enableSeedRatio,
          'seedRatio': config.seedRatioLimit,
          'enableDownloadLimit': config.enableDownloadSpeedLimit,
          'downloadLimit': config.downloadSpeedLimit,
          'enableUploadLimit': config.enableUploadSpeedLimit,
          'uploadLimit': config.uploadSpeedLimit,
          'maxConnections': config.peerLimitGlobal,
          'maxPeerPerTorrent': config.peerLimitPerTorrent,
          'port': config.peerPort,
          'enableDht': config.dhtEnabled,
          'enablePex': config.pexEnabled,
        },
        (v) => service.saveConfig(
          server,
          TransmissionConfig(
            dir: v['downloadPath'] as String,
            maxDownloadCount: v['downloadCount'] as int,
            maxSeedCount: v['seedCount'] as int,
            enableSeedRatio: v['enableSeedRatio'] as bool,
            seedRatioLimit: v['seedRatio'] as double,
            enableDownloadSpeedLimit: v['enableDownloadLimit'] as bool,
            downloadSpeedLimit: v['downloadLimit'] as int,
            enableUploadSpeedLimit: v['enableUploadLimit'] as bool,
            uploadSpeedLimit: v['uploadLimit'] as int,
            peerLimitGlobal: v['maxConnections'] as int,
            peerLimitPerTorrent: v['maxPeerPerTorrent'] as int,
            peerPort: v['port'] as int,
            dhtEnabled: v['enableDht'] as bool,
            pexEnabled: v['enablePex'] as bool,
            lpdEnabled: config.lpdEnabled,
            portForwardingEnabled: config.portForwardingEnabled,
            encryption: config.encryption,
          ),
        ),
      );
  }
}
