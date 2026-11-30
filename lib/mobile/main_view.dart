import 'dart:ui';

import 'package:bit_flow/components/header/header_funcs.dart';
import 'package:bit_flow/getx/store_get.dart';
import 'package:bit_flow/components/header/active_buttons.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/mobile/pages/download_m.dart';
import 'package:bit_flow/mobile/pages/finish_m.dart';
import 'package:bit_flow/mobile/pages/settings_m.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  final StatusGet statusGet = Get.find();
  final FuncsService funcsService = Get.find();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      funcsService.init(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Obx(
      () => Scaffold(
        extendBody: true,
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            pageToText(statusGet.page.value),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          scrolledUnderElevation: 0.0,
          actions: [
            if (statusGet.selectMode.value)
              TextButton(
                onPressed: () {
                  statusGet.selectMode.value = false;
                  statusGet.selectList.value = [];
                },
                child: Text('cancel'.tr),
              ),
            if (statusGet.page.value != Pages.settings &&
                !statusGet.selectMode.value)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: SortButton(page: statusGet.page.value),
              ),
          ],
        ),
        bottomNavigationBar: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface.withAlpha(232),
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 200),
                child: statusGet.selectMode.value
                    ? BottomAppBar(
                        key: Key('selectMode'),
                        color: Colors.transparent,
                        elevation: 0,
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (statusGet.page.value == Pages.active) {
                                  if (statusGet.selectList.length ==
                                      statusGet.activeTasks.length) {
                                    statusGet.selectList.value = [];
                                    return;
                                  }
                                  statusGet.selectList.assignAll(
                                    statusGet.activeTasks,
                                  );
                                } else {
                                  if (statusGet.selectList.length ==
                                      statusGet.finishedTask.length) {
                                    statusGet.selectList.value = [];
                                    return;
                                  }
                                  statusGet.selectList.assignAll(
                                    statusGet.finishedTask,
                                  );
                                }
                              },
                              icon: Icon(Icons.checklist_rounded, size: 25),
                            ),
                            Expanded(child: Container()),
                            if (statusGet.page.value == Pages.active)
                              IconButton(
                                onPressed: statusGet.selectList.isEmpty
                                    ? null
                                    : () {
                                        funcsService.multiPause(context);
                                      },
                                icon: Icon(Icons.pause_rounded, size: 25),
                              ),
                            if (statusGet.page.value == Pages.active)
                              const SizedBox(width: 10),
                            if (statusGet.page.value == Pages.active)
                              IconButton(
                                onPressed: statusGet.selectList.isEmpty
                                    ? null
                                    : () {
                                        funcsService.multiContinue(context);
                                      },
                                icon: Icon(Icons.play_arrow_rounded, size: 25),
                              ),
                            const SizedBox(width: 10),
                            IconButton(
                              onPressed: statusGet.selectList.isEmpty
                                  ? null
                                  : () {
                                      funcsService.delSelected(
                                        context,
                                        statusGet.page.value,
                                      );
                                    },
                              icon: Icon(Icons.delete_rounded, size: 25),
                            ),
                            if (statusGet.page.value == Pages.finish)
                              const SizedBox(width: 10),
                            if (statusGet.page.value == Pages.finish)
                              IconButton(
                                onPressed: statusGet.selectList.isEmpty
                                    ? null
                                    : () {
                                        funcsService.reDownloadSelected(
                                          context,
                                        );
                                      },
                                icon: Icon(Icons.refresh_rounded, size: 25),
                              ),
                          ],
                        ),
                      )
                    : NavigationBar(
                        key: Key("default"),
                        destinations: [
                          NavigationDestination(
                            icon: Icon(Icons.downloading_rounded),
                            label: "active".tr,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.download_done_rounded),
                            label: "finished".tr,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.tune_rounded),
                            label: "settings".tr,
                          ),
                        ],
                        selectedIndex: statusGet.page.value.index,
                        onDestinationSelected: (int index) {
                          statusGet.page.value = Pages.values[index];
                        },
                      ),
              ),
            ),
          ),
        ),
        body: IndexedStack(
          index: statusGet.page.value.index,
          children: [DownloadM(), FinishM(), SettingsM()],
        ),
        floatingActionButton:
            statusGet.selectMode.value || Get.find<StoreGet>().servers.isEmpty
            ? null
            : statusGet.page.value == Pages.active
            ? FloatingActionButton(
                tooltip: 'addTask'.tr,
                onPressed: () => addTaskDialog(context),
                child: Center(child: Icon(Icons.add_rounded)),
              )
            : statusGet.page.value == Pages.finish &&
                  statusGet.finishedTask.isNotEmpty
            ? FloatingActionButton(
                tooltip: 'clearFinished'.tr,
                onPressed: () => funcsService.delAllFinishedTasks(context),
                child: Center(child: Icon(Icons.delete_rounded, size: 20)),
              )
            : null,
      ),
    );
  }
}
