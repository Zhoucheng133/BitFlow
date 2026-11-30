import 'package:bit_flow/components/settings/settings_content.dart';
import 'package:flutter/material.dart';

class SettingsM extends StatelessWidget {
  const SettingsM({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 12),
    child: SettingsContent(),
  );
}
