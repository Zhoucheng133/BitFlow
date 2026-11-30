import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bit_flow/components/dialogs.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/service/aria.dart';
import 'package:bit_flow/service/qbit.dart';
import 'package:bit_flow/service/trans.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:bit_flow/types/task_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

bool isDesktop() {
  if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
    return true;
  }
  return false;
}

class FuncsService extends GetxController {
  Timer? interval;
  final StoreGet storeGet = Get.find();
  final StatusGet statusGet = Get.find();
  final AriaService ariaService = Get.find();
  final QbitService qbitService = Get.find();
  final TransmissionService transmissionService = Get.find();

  late Worker pageListener;
  late Worker serverListener;
  late Worker selectListener;

  String convertType(StoreType type) {
    switch (type) {
      case StoreType.aria:
        return "Aria";
      case StoreType.qbit:
        return "qBittorrent";
      case StoreType.transmission:
        return "Transmission";
    }
  }

  FuncsService() {
    pageListener = ever(statusGet.page, (_) async {
      statusGet.selectMode.value = false;
      statusGet.loadOk.value = false;
      await getTasks();
    });

    Future<void> onServerChanged() async {
      statusGet.selectMode.value = false;
      statusGet.loadOk.value = false;
      statusGet.activeTasks.value = [];
      statusGet.finishedTask.value = [];
      if (storeGet.currentServer == null) {
        statusGet.loadOk.value = true;
        interval?.cancel();
        interval = null;
        return;
      }
      _startPolling();
      await getTasks();
    }

    serverListener = ever(statusGet.sevrerIndex, (_) => onServerChanged());

    selectListener = ever(statusGet.selectMode, (bool select) {
      if (!select) {
        statusGet.selectList.value = [];
      }
    });
  }

  @override
  void onClose() {
    super.onClose();
    pageListener.dispose();
    serverListener.dispose();
    interval?.cancel();
    selectListener.dispose();
  }

  List<String> splitUrls(String url) {
    return url.split("\n");
  }

  void addTaskHandler(String url) {
    final server = storeGet.currentServer;
    if (server == null) return;
    switch (server.type) {
      case StoreType.aria:
        for (String urlItem in splitUrls(url)) {
          ariaService.addTask(urlItem, server);
        }
        break;
      case StoreType.qbit:
        for (String urlItem in splitUrls(url)) {
          qbitService.addTask(urlItem, server);
        }
        break;
      case StoreType.transmission:
        for (String urlItem in splitUrls(url)) {
          transmissionService.addTask(urlItem, server);
        }
        break;
    }
    getTasks();
  }

  Future<void> addTorrentTaskHandler(String filePath) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    switch (server.type) {
      case StoreType.aria:
        File file = File(filePath);
        final bytes = await file.readAsBytes();
        final base64Torrent = base64Encode(bytes);
        ariaService.addTorrentTask(base64Torrent, server);
        break;
      case StoreType.qbit:
        qbitService.addTorrentTask(filePath, server);
        break;
      case StoreType.transmission:
        File file = File(filePath);
        final bytes = await file.readAsBytes();
        final base64Torrent = base64Encode(bytes);
        transmissionService.addTorrentTask(base64Torrent, server);
        break;
    }
  }

  Future<void> getTasks() async {
    final targetServer = storeGet.currentServer;
    if (targetServer == null) {
      statusGet.activeTasks.value = [];
      statusGet.finishedTask.value = [];
      statusGet.loadOk.value = true;
      return;
    }
    final targetPage = statusGet.page.value;
    if (targetPage == Pages.settings) return;
    List<TaskItem> tasks = [];
    switch (targetServer.type) {
      case StoreType.aria:
        tasks = await ariaService.getTasks(targetPage, targetServer);
        break;
      case StoreType.qbit:
        tasks = await qbitService.getTasks(targetPage, targetServer);
        break;
      case StoreType.transmission:
        tasks = await transmissionService.getTasks(targetPage, targetServer);
        break;
    }
    if (statusGet.page.value != targetPage ||
        storeGet.currentServer != targetServer) {
      return;
    }
    statusGet.makeTasks(tasks, targetServer.type);
    statusGet.loadOk.value = true;
  }

  Future<void> delAllFinishedTasks(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    bool confirm = await showConfirmDialog(
      context,
      "deleteAllFinishedTask".tr,
      "deleteAllFinishedTaskContent".tr,
      okText: 'delete'.tr,
    );
    if (!confirm || storeGet.currentServer != server) {
      return;
    }
    switch (server.type) {
      case StoreType.aria:
        ariaService.clearFinished(server);
        break;
      case StoreType.qbit:
        final List<String> finishedList = statusGet.finishedTask
            .map((item) => item.id)
            .toList();
        final hashes = finishedList.join('|');
        qbitService.delFinishedTask(server, hashes);
        break;
      case StoreType.transmission:
        final List<String> finishedList = statusGet.finishedTask
            .map((item) => item.id)
            .toList();
        transmissionService.delFinishedTask(server, finishedList);
        break;
    }
    getTasks();
  }

  Future<void> delSelected(BuildContext context, Pages page) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    if (statusGet.selectList.isEmpty) {
      await showErrWarnDialog(
        context,
        "invalidOperation".tr,
        "noTaskSelected".tr,
      );
      return;
    }
    bool confirm = await showConfirmDialog(
      context,
      "deleteSelectedTask".tr,
      "deleteSelectedTaskContent".tr,
      okText: 'delete'.tr,
    );
    if (!confirm || storeGet.currentServer != server) return;
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.selectList) {
          if (page == Pages.active) {
            await ariaService.delActiveTask(item.id, server);
          } else if (page == Pages.finish) {
            await ariaService.delFinishedTask(item.id, server);
          }
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.selectList
            .map((item) => item.id)
            .toList()
            .join('|');
        if (context.mounted) {
          final delFile = await showConfirmDialog(
            context,
            "deleteFile".tr,
            "deleteFileContent".tr,
            okText: 'deleteFile'.tr,
          );
          await qbitService.delActiveTask(server, hashes, delFile: delFile);
        }
        break;
      case StoreType.transmission:
        List<String> ids = statusGet.selectList.map((item) => item.id).toList();
        await transmissionService.delActiveTask(server, ids);
        break;
    }
    getTasks();
    statusGet.selectMode.value = false;
  }

  Future<void> multiContinue(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    if (statusGet.selectList.isEmpty) {
      await showErrWarnDialog(
        context,
        "invalidOperation".tr,
        "noTaskSelected".tr,
      );
      return;
    }
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.selectList) {
          await ariaService.continueTask(item.id, server);
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.selectList
            .map((item) => item.id)
            .toList()
            .join('|');
        await qbitService.continueTask(server, hashes);
        break;
      case StoreType.transmission:
        final List<String> ids = statusGet.selectList
            .map((item) => item.id)
            .toList();
        await transmissionService.continueTask(server, ids);
        break;
    }
    getTasks();
    statusGet.selectMode.value = false;
  }

  Future<void> multiPause(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    if (statusGet.selectList.isEmpty) {
      await showErrWarnDialog(
        context,
        "invalidOperation".tr,
        "noTaskSelected".tr,
      );
      return;
    }
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.selectList) {
          await ariaService.pauseTask(item.id, server);
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.selectList
            .map((item) => item.id)
            .toList()
            .join('|');
        await qbitService.pauseTask(server, hashes);
        break;
      case StoreType.transmission:
        final List<String> ids = statusGet.selectList
            .map((item) => item.id)
            .toList();
        await transmissionService.pauseTask(server, ids);
        break;
    }
    getTasks();
    statusGet.selectMode.value = false;
  }

  Future<void> pauseAll(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    bool confirm = await showConfirmDialog(
      context,
      "pauseAll".tr,
      "pauseAllContent".tr,
      okText: "pause".tr,
    );
    if (!confirm || storeGet.currentServer != server) return;
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.activeTasks) {
          await ariaService.pauseTask(item.id, server);
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.activeTasks
            .map((item) => item.id)
            .toList()
            .join('|');
        await qbitService.pauseTask(server, hashes);
        break;
      case StoreType.transmission:
        final List<String> ids = statusGet.activeTasks
            .map((item) => item.id)
            .toList();
        await transmissionService.pauseTask(server, ids);
        break;
    }
    getTasks();
  }

  Future<void> continueAll(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    bool confirm = await showConfirmDialog(
      context,
      "resumeAll".tr,
      "resumeAllContent".tr,
      okText: "resume".tr,
    );
    if (!confirm || storeGet.currentServer != server) return;
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.activeTasks) {
          await ariaService.continueTask(item.id, server);
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.activeTasks
            .map((item) => item.id)
            .toList()
            .join('|');
        await qbitService.continueTask(server, hashes);
        break;
      case StoreType.transmission:
        final List<String> ids = statusGet.activeTasks
            .map((item) => item.id)
            .toList();
        await transmissionService.continueTask(server, ids);
        break;
    }
    getTasks();
  }

  Future<void> reDownloadSelected(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) return;
    if (statusGet.selectList.isEmpty) {
      await showErrWarnDialog(
        context,
        "invalidOperation".tr,
        "noTaskSelected".tr,
      );
      return;
    }
    bool confirm = await showConfirmDialog(
      context,
      "redownloadSelected".tr,
      "redownloadSelectedContent".tr,
      okText: "continue".tr,
    );
    if (!confirm || storeGet.currentServer != server) return;
    switch (server.type) {
      case StoreType.aria:
        for (var item in statusGet.selectList) {
          await ariaService.delFinishedTask(item.id, server);
          await ariaService.addTask(item.link, server);
        }
        break;
      case StoreType.qbit:
        final String hashes = statusGet.selectList
            .map((item) => item.id)
            .toList()
            .join('|');
        await qbitService.delFinishedTask(server, hashes, delFile: true);
        for (TaskItem item in statusGet.selectList) {
          await qbitService.addTask(item.link, server);
        }
        break;
      case StoreType.transmission:
        final List<String> ids = statusGet.selectList
            .map((item) => item.id)
            .toList();
        await transmissionService.delFinishedTask(server, ids, delFile: true);
        for (TaskItem item in statusGet.selectList) {
          await transmissionService.addTask(item.link, server);
        }
        break;
    }
    getTasks();
    statusGet.selectMode.value = false;
  }

  Future<void> init(BuildContext context) async {
    final server = storeGet.currentServer;
    if (server == null) {
      statusGet.loadOk.value = true;
      return;
    }
    final valid = await server.checkItem().timeout(
      const Duration(seconds: 8),
      onTimeout: () => false,
    );
    if (storeGet.currentServer != server) return;
    _startPolling();
    if (!valid) {
      statusGet.loadOk.value = true;
      if (context.mounted) {
        await showErrWarnDialog(
          context,
          'requestErr'.tr,
          "${'request'.tr} ${convertType(server.type)} ${'err'.tr}",
        );
      }
      return;
    }
    await getTasks();
  }

  void _startPolling() {
    interval?.cancel();
    if (storeGet.currentServer == null) return;
    interval = Timer.periodic(
      Duration(milliseconds: storeGet.freq.value),
      (_) => getTasks(),
    );
  }

  void reLoadService() {
    _startPolling();
  }
}
