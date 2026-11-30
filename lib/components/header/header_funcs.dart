import 'package:bit_flow/getx/status_get.dart';
import 'package:bit_flow/service/funcs.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SortButton extends StatelessWidget {
  final Pages page;
  const SortButton({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    final status = Get.find<StatusGet>();
    final order = page == Pages.active
        ? status.activeOrder
        : status.finishOrder;
    return Obx(
      () => PopupMenuButton<OrderTypes>(
        tooltip: 'sortTasks'.tr,
        initialValue: order.value,
        icon: const Icon(Icons.sort_rounded, size: 21),
        onSelected: (value) {
          order.value = value;
          Get.find<FuncsService>().getTasks();
        },
        itemBuilder: (context) => [
          for (final type in OrderTypes.values)
            CheckedPopupMenuItem(
              value: type,
              checked: type == order.value,
              child: Text(orderToString(type)),
            ),
        ],
      ),
    );
  }
}
