import 'dart:convert';

import 'package:bit_flow/components/dialogs.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/types/store_item.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoreGet extends GetxController {
  final StatusGet statusGet = Get.find();
  final servers = <StoreItem>[].obs;
  final starIndex = 0.obs;
  final defaultActiveOrder = OrderTypes.addOld.obs;
  final defaultFinishOrder = OrderTypes.addNew.obs;
  final sidebarWidth = 184.0.obs;
  final freq = 1500.obs;
  late SharedPreferences prefs;

  StoreItem? get currentServer {
    final index = statusGet.sevrerIndex.value;
    return index >= 0 && index < servers.length ? servers[index] : null;
  }

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('store');
    if (stored != null) {
      try {
        servers.assignAll(
          (jsonDecode(stored) as List)
              .map(
                (item) => StoreItem(
                  item['name'],
                  StoreType.values[item['type']],
                  item['url'],
                  item['username'],
                  item['password'],
                ),
              )
              .toList(),
        );
      } on Object {
        // A missing or unreadable configuration opens the empty server list.
      }
    }
    final defaultIndex = prefs.getInt('star') ?? 0;
    if (defaultIndex >= 0 && defaultIndex < servers.length) {
      starIndex.value = defaultIndex;
      statusGet.sevrerIndex.value = defaultIndex;
    }
    statusGet.initOk.value = servers.isNotEmpty;
    final activeOrder = prefs.getInt('defaultActiveOrder');
    final finishOrder = prefs.getInt('defaultFinishOrder');
    if (activeOrder != null &&
        activeOrder >= 0 &&
        activeOrder < OrderTypes.values.length) {
      statusGet.activeOrder.value = defaultActiveOrder.value =
          OrderTypes.values[activeOrder];
    }
    if (finishOrder != null &&
        finishOrder >= 0 &&
        finishOrder < OrderTypes.values.length) {
      statusGet.finishOrder.value = defaultFinishOrder.value =
          OrderTypes.values[finishOrder];
    }
    freq.value = prefs.getInt('freq') ?? 1500;
    sidebarWidth.value = prefs.getDouble('sidebarWidth') ?? 184.0;
  }

  void saveSideBarWidth(double width) {
    sidebarWidth.value = width;
    prefs.setDouble('sidebarWidth', width);
  }

  Future<void> saveServer(StoreItem item, {StoreItem? original}) async {
    final previous = currentServer;
    if (original == null) {
      servers.add(item);
      _select(servers.length - 1, previous);
    } else {
      final index = servers.indexOf(original);
      if (index < 0) return;
      servers[index] = item;
      _select(statusGet.sevrerIndex.value, previous);
    }
    statusGet.initOk.value = true;
    await _persistServers();
  }

  void _select(int index, StoreItem? previous) {
    if (index != statusGet.sevrerIndex.value) {
      statusGet.sevrerIndex.value = index;
    } else if (currentServer != previous) {
      // The same slot can now represent an edited, replaced, or removed server.
      statusGet.sevrerIndex.refresh();
    }
  }

  Future<void> _persistServers() async {
    await prefs.setString(
      'store',
      jsonEncode(servers.map((item) => item.toMap()).toList()),
    );
  }

  Future<void> delStore(BuildContext context, int index) async {
    final item = servers[index];
    final ok = await showConfirmDialog(
      context,
      'deleteDownloader'.tr,
      item.name,
      okText: 'delete'.tr,
    );
    if (!ok || !servers.contains(item)) return;
    final previous = currentServer;
    final defaultServer = servers[starIndex.value];
    servers.remove(item);
    final newDefault = servers.indexOf(defaultServer);
    final defaultIndex = newDefault < 0 ? 0 : newDefault;
    final nextIndex = previous == null ? -1 : servers.indexOf(previous);
    _select(nextIndex < 0 ? defaultIndex : nextIndex, previous);
    statusGet.initOk.value = servers.isNotEmpty;
    await Future.wait([setStar(defaultIndex), _persistServers()]);
  }

  Future<void> showFreqDialog(BuildContext context) async {
    freq.value = await freqDialogContent(context, freq.value);
    await prefs.setInt('freq', freq.value);
  }

  Future<void> setStar(int index) async {
    starIndex.value = index;
    await prefs.setInt('star', index);
  }
}
