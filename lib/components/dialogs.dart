import 'package:bit_flow/components/about_content.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> showErrWarnDialog(
  BuildContext context,
  String title,
  String content, {
  String okText = "",
}) async {
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(okText.isEmpty ? "ok".tr : okText),
        ),
      ],
    ),
  );
}

Future<bool> showConfirmDialog(
  BuildContext context,
  String title,
  String content, {
  String okText = "",
}) async {
  bool ok = false;
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("cancel".tr),
        ),
        ElevatedButton(
          onPressed: () {
            ok = true;
            Navigator.pop(context);
          },
          child: Text(okText.isEmpty ? "ok".tr : okText),
        ),
      ],
    ),
  );
  return ok;
}

Future<void> showAbout(BuildContext context) async {
  final packageInfo = await PackageInfo.fromPlatform();
  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('about'.tr),
      content: AboutContent(version: 'v${packageInfo.version}'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('ok'.tr),
        ),
      ],
    ),
  );
}

Future<int> freqDialogContent(BuildContext context, int storeFreq) async {
  int freq = storeFreq;

  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("updateFrequency".tr),
      content: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("recommendFreq".tr),
              const SizedBox(height: 10),
              Text("$freq ${'ms'.tr} / ${freq / 1000} ${'s'.tr}"),
              const SizedBox(height: 5),
              SliderTheme(
                data: SliderThemeData(
                  overlayColor: Colors.transparent,
                  mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.basic),
                ),
                child: Slider(
                  value: freq.toDouble(),
                  min: 500,
                  max: 10000,
                  divisions: 19,
                  onChanged: (double val) {
                    setState(() {
                      freq = val.round();
                    });
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            freq = storeFreq;
            Navigator.pop(context);
          },
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: Text('ok'.tr),
        ),
      ],
    ),
  );

  return freq;
}

void languageDialog(BuildContext context) {
  final statusGet = Get.find<StatusGet>();

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("language".tr),
      content: StatefulBuilder(
        builder: (context, setState) {
          return DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              focusColor: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              padding: EdgeInsets.symmetric(horizontal: 10),
              value: statusGet.lang.value.name,
              items: supportedLocales
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item.name,
                      child: Text(item.name),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                final index = supportedLocales.indexWhere(
                  (element) => element.name == val,
                );
                statusGet.changeLanguage(index);
              },
            ),
          );
        },
      ),
      actions: [
        ElevatedButton(
          child: Text('ok'.tr),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    ),
  );
}
