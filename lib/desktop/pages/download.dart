import 'package:bit_flow/components/header/header.dart';
import 'package:bit_flow/components/task_components/task_list.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DownloadPage extends StatelessWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Header(name: 'active'.tr, page: Pages.active),
      const Expanded(child: TaskList(finished: false)),
    ],
  );
}
