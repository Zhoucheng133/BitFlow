import 'package:bit_flow/components/header/header.dart';
import 'package:bit_flow/components/task_components/task_list.dart';
import 'package:bit_flow/getx/status_get.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FinishPage extends StatelessWidget {
  const FinishPage({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Header(name: 'finished'.tr, page: Pages.finish),
      const Expanded(child: TaskList(finished: true)),
    ],
  );
}
