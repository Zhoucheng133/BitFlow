import 'package:bit_flow/components/task_components/task_list.dart';
import 'package:flutter/material.dart';

class DownloadM extends StatelessWidget {
  const DownloadM({super.key});

  @override
  Widget build(BuildContext context) =>
      const TaskList(finished: false, mobile: true);
}
