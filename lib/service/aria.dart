import 'dart:convert';

import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:bit_flow/types/task_item.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class AriaConfig {
  // 允许覆盖【allow-overwrite】
  bool allowOverwrite;
  // 下载位置【dir】
  String dir;
  // 最多同时下载个数【max-concurrent-downloads】
  int maxDownloads;
  // 做种时间【seed-time】
  int seedTime;
  // 下载限制【max-overall-download-limit】
  int downloadLimit;
  // 上传限制【max-overall-upload-limit】
  int uploadLimit;
  // 用户代理【user-agent】
  String userAgent;
  // 做种比率【seed-ratio】
  double seedRatio;
  // 启用全局下载限速【enable-http-pipelining / max-overall-download-limit > 0】
  bool enableDownloadLimit;
  // 启用全局上传限速
  bool enableUploadLimit;
  // 最大连接数【max-connection-per-server】
  int maxConnectionPerServer;
  // 单种子最大连接peer数【bt-max-peers】
  int btMaxPeers;
  // 监听端口【listen-port】
  int listenPort;
  // 启用DHT【enable-dht】
  bool enableDht;
  // 启用IPv6 DHT【enable-dht6】
  bool enableDht6;
  // 种子分享率【seed-ratio】
  bool enableSeedRatio;

  AriaConfig({
    required this.allowOverwrite,
    required this.dir,
    required this.maxDownloads,
    required this.seedTime,
    required this.downloadLimit,
    required this.uploadLimit,
    required this.userAgent,
    required this.seedRatio,
    required this.enableDownloadLimit,
    required this.enableUploadLimit,
    required this.maxConnectionPerServer,
    required this.btMaxPeers,
    required this.listenPort,
    required this.enableDht,
    required this.enableDht6,
    required this.enableSeedRatio,
  });
}

class AriaService extends GetxController {
  Future<Map> httpRequest(Map data, String aria) async {
    final url = Uri.parse(aria);
    final body = json.encode(data);
    final response = await http
        .post(url, headers: {'Content-Type': 'application/json'}, body: body)
        .timeout(Duration(seconds: 5));
    if (response.statusCode == 200) {
      return json.decode(utf8.decode(response.bodyBytes));
    } else {
      return {};
    }
  }

  Future<List<TaskItem>?> getActive(StoreItem item) async {
    try {
      final data = (await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.tellActive",
        "id": "bitflow",
        "params": ["token:${item.password}"],
      }, item.url))['result'];
      List<TaskItem> ls = [];
      for (var task in data) {
        String name = "";
        try {
          name = task['bittorrent']['info']['name'];
        } catch (_) {
          name = p.basename(task['files'][0]['path']);
        }
        String link = "";
        try {
          link = task['infoHash'];
        } catch (_) {
          link = task['files'][0]['uris'][0]['uri'];
        }
        int completeBytes = int.parse(task['completedLength']);
        int downloadSpeed = int.parse(task['downloadSpeed']);
        int uploadSpeed = int.parse(task['uploadSpeed']);
        int size = int.parse(task['totalLength']);
        String path = task['dir'];
        String gid = task['gid'];
        List<FileItem> files = [];
        TaskStatus status = TaskStatus.download;
        for (var file in task['files']) {
          files.add(
            FileItem(
              p.basename(file['path']),
              int.parse(file['length']),
              file['path'],
              int.parse(file['completedLength']),
            ),
          );
        }
        if (task['completedLength'] == task['totalLength'] &&
            task['status'] == 'active' &&
            size != 0) {
          status = TaskStatus.seeding;
        }
        int uploaded = int.parse(task['uploadLength']);
        String errorCode = task['errorCode'] ?? "";
        String errorMessage = task['errorMessage'] ?? "";
        ls.add(
          TaskItem(
            name: name,
            size: size,
            files: files,
            status: status,
            link: link,
            path: path,
            downloadSpeed: downloadSpeed,
            uploadSpeed: uploadSpeed,
            completeBytes: completeBytes,
            id: gid,
            addTime: null,
            uploaded: uploaded,
            type: StoreType.aria,
            errorCode: errorCode,
            errorMessage: errorMessage,
          ),
        );
      }
      return ls;
    } catch (_) {}
    return null;
  }

  Future<List<TaskItem>?> getWait(StoreItem item) async {
    try {
      final data = (await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.tellWaiting",
        "id": "bitflow",
        "params": ["token:${item.password}", 0, 1000],
      }, item.url))['result'];
      List<TaskItem> ls = [];
      for (var task in data) {
        String name = "";
        try {
          name = task['bittorrent']['info']['name'];
        } catch (_) {
          name = p.basename(task['files'][0]['path']);
        }
        String link = "";
        try {
          link = task['infoHash'];
        } catch (_) {
          link = task['files'][0]['uris'][0]['uri'];
        }
        int completeBytes = int.parse(task['completedLength']);
        int downloadSpeed = int.parse(task['downloadSpeed']);
        int uploadSpeed = int.parse(task['uploadSpeed']);
        int size = int.parse(task['totalLength']);
        String path = task['dir'];
        String gid = task['gid'];
        List<FileItem> files = [];
        for (var file in task['files']) {
          files.add(
            FileItem(
              p.basename(file['path']),
              int.parse(file['length']),
              file['path'],
              int.parse(file['completedLength']),
            ),
          );
        }
        TaskStatus status = task['status'] == 'paused'
            ? TaskStatus.pause
            : TaskStatus.wait;
        int uploaded = int.parse(task['uploadLength']);
        String errorCode = task['errorCode'] ?? "";
        String errorMessage = task['errorMessage'] ?? "";
        ls.add(
          TaskItem(
            name: name,
            size: size,
            files: files,
            status: status,
            link: link,
            path: path,
            downloadSpeed: downloadSpeed,
            uploadSpeed: uploadSpeed,
            completeBytes: completeBytes,
            id: gid,
            addTime: null,
            uploaded: uploaded,
            type: StoreType.aria,
            errorCode: errorCode,
            errorMessage: errorMessage,
          ),
        );
      }
      return ls;
    } catch (e) {
      return null;
    }
  }

  Future<List<TaskItem>?> getFinish(StoreItem item) async {
    try {
      final data = (await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.tellStopped",
        "id": "bitflow",
        "params": ["token:${item.password}", 0, 1000],
      }, item.url))['result'];
      List<TaskItem> ls = [];
      for (var task in data) {
        String name = "";
        try {
          name = task['bittorrent']['info']['name'];
        } catch (_) {
          name = p.basename(task['files'][0]['path']);
        }
        String link = "";
        try {
          link = task['infoHash'];
        } catch (_) {
          link = task['files'][0]['uris'][0]['uri'];
        }
        int completeBytes = int.parse(task['completedLength']);
        int downloadSpeed = int.parse(task['downloadSpeed']);
        int uploadSpeed = int.parse(task['uploadSpeed']);
        int size = int.parse(task['totalLength']);
        String path = task['dir'];
        String gid = task['gid'];
        List<FileItem> files = [];
        for (var file in task['files']) {
          files.add(
            FileItem(
              p.basename(file['path']),
              int.parse(file['length']),
              file['path'],
              int.parse(file['completedLength']),
            ),
          );
        }
        TaskStatus status = TaskStatus.finish;
        int uploaded = int.parse(task['uploadLength']);
        String errorCode = task['errorCode'] ?? "";
        String errorMessage = task['errorMessage'] ?? "";
        bool isStopped = task['status'] == 'removed';
        ls.add(
          TaskItem(
            name: name,
            size: size,
            files: files,
            status: status,
            link: link,
            path: path,
            downloadSpeed: downloadSpeed,
            uploadSpeed: uploadSpeed,
            completeBytes: completeBytes,
            id: gid,
            addTime: null,
            uploaded: uploaded,
            type: StoreType.aria,
            errorCode: errorCode,
            errorMessage: errorMessage,
            isStopped: isStopped,
          ),
        );
      }
      return ls;
    } catch (_) {}
    return null;
  }

  Future<List<TaskItem>> getTasks(Pages page, StoreItem item) async {
    if (page == Pages.active) {
      List active = (await getActive(item)) ?? [];
      List wait = (await getWait(item)) ?? [];
      return [...active, ...wait];
    } else if (page == Pages.finish) {
      List<TaskItem> finish = (await getFinish(item)) ?? [];
      return finish;
    }
    return [];
  }

  Future<void> addTask(String downloadUrl, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.addUri",
        "id": "bitflow",
        "params": [
          "token:${item.password}",
          [downloadUrl],
          {},
        ],
      }, item.url);
    } catch (_) {}
  }

  Future<void> addTorrentTask(String base64, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.addTorrent",
        "id": "bitflow",
        "params": ["token:${item.password}", base64, [], {}],
      }, item.url);
    } catch (_) {}
  }

  Future<void> delActiveTask(String id, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.remove",
        "id": "bitflow",
        "params": ["token:${item.password}", id],
      }, item.url);
    } catch (_) {}
  }

  Future<void> delFinishedTask(String id, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.removeDownloadResult",
        "id": "bitflow",
        "params": ["token:${item.password}", id],
      }, item.url);
    } catch (_) {}
  }

  Future<void> pauseTask(String id, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.pause",
        "id": "bitflow",
        "params": ["token:${item.password}", id],
      }, item.url);
    } catch (_) {}
  }

  Future<void> continueTask(String id, StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.unpause",
        "id": "bitflow",
        "params": ["token:${item.password}", id],
      }, item.url);
    } catch (_) {}
  }

  Future<void> clearFinished(StoreItem item) async {
    try {
      await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.purgeDownloadResult",
        "id": "bitflow",
        "params": ["token:${item.password}"],
      }, item.url);
    } catch (_) {}
  }

  Future<String?> getVersion(StoreItem item) async {
    if (item.type != StoreType.aria) {
      return null;
    }
    try {
      return (await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.getVersion",
        "id": "bitflow",
        "params": ["token:${item.password}"],
      }, item.url))['result']['version'];
    } catch (_) {
      return null;
    }
  }

  // 获取全局设置
  Future<AriaConfig?> getGlobalSettings(StoreItem item) async {
    try {
      final data = (await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.getGlobalOption",
        "id": "bitflow",
        "params": ["token:${item.password}"],
      }, item.url))['result'];

      int dlLimit =
          int.tryParse(data['max-overall-download-limit'] ?? '0') ?? 0;
      int ulLimit = int.tryParse(data['max-overall-upload-limit'] ?? '0') ?? 0;
      double sRatio = double.tryParse(data['seed-ratio'] ?? '1.0') ?? 1.0;

      return AriaConfig(
        allowOverwrite: data['allow-overwrite'] == 'true',
        dir: data['dir'] ?? '',
        maxDownloads:
            int.tryParse(data['max-concurrent-downloads'] ?? '5') ?? 5,
        seedTime: int.tryParse(data['seed-time'] ?? '0') ?? 0,
        downloadLimit: dlLimit,
        uploadLimit: ulLimit,
        userAgent: data['user-agent'] ?? '',
        seedRatio: sRatio,
        enableDownloadLimit: dlLimit > 0,
        enableUploadLimit: ulLimit > 0,
        maxConnectionPerServer:
            int.tryParse(data['max-connection-per-server'] ?? '16') ?? 16,
        btMaxPeers: int.tryParse(data['bt-max-peers'] ?? '55') ?? 55,
        listenPort: int.tryParse(data['listen-port'] ?? '6881') ?? 6881,
        enableDht: data['enable-dht'] != 'false',
        enableDht6: data['enable-dht6'] != 'false',
        enableSeedRatio: sRatio > 0,
      );
    } catch (_) {
      return null;
    }
  }

  // 修改全局设置
  Future<bool> changeGlobalSettings(StoreItem item, Map settings) async {
    try {
      final response = await httpRequest({
        "jsonrpc": "2.0",
        "method": "aria2.changeGlobalOption",
        "id": "bitflow",
        "params": ["token:${item.password}", settings],
      }, item.url);
      return response['result'] == 'OK';
    } catch (_) {
      return false;
    }
  }
}
