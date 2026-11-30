import 'package:bit_flow/components/task_components/task_list.dart';
import 'package:flutter/material.dart';

class FinishM extends StatelessWidget {
  const FinishM({super.key});

  @override
  Widget build(BuildContext context) =>
      const TaskList(finished: true, mobile: true);
}
