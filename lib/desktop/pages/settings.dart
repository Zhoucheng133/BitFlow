import 'package:bit_flow/components/header/header.dart';
import 'package:bit_flow/components/settings/settings_content.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Header(name: 'settings'.tr, page: Pages.settings),
        const Expanded(child: SettingsContent()),
      ],
    );
  }
}
