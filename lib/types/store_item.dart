import 'package:bit_flow/service/aria.dart';
import 'package:bit_flow/service/qbit.dart';
import 'package:bit_flow/service/trans.dart';
import 'package:get/get.dart';

enum StoreType { aria, qbit, transmission }

class StoreItem {
  const StoreItem(this.name, this.type, this.url, this.username, this.password);

  final String name;
  final StoreType type;
  final String url;
  final String? username;
  final String password;

  Map<String, dynamic> toMap() => {
    "name": name,
    "type": type.index,
    "url": url,
    "username": username ?? "",
    "password": password,
  };

  Future<bool> checkItem() async {
    switch (type) {
      case StoreType.aria:
        return await Get.find<AriaService>().getVersion(this) != null;
      case StoreType.qbit:
        return Get.find<QbitService>().check(this);
      case StoreType.transmission:
        return Get.find<TransmissionService>().check(this);
    }
  }
}
