import 'package:get/get.dart';
import 'package:hamustra_mobile/services/network_controller.dart';
import 'package:hamustra_mobile/services/auth_controller.dart';

class DependencyInjection {
  
  static void init() {
    Get.put<NetworkController>(NetworkController(),permanent:true);
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}