import 'package:flutter/material.dart';
import 'package:hamustra_mobile/services/depedency_injection.dart';
import 'package:hamustra_mobile/auth/login_screen.dart';
import 'package:hamustra_mobile/services/network_controller.dart';
import 'package:hamustra_mobile/services/auth_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:hamustra_mobile/layout/main_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'method/api.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DependencyInjection.init();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
   final AuthController _authController = Get.find<AuthController>();

    void initState() {
    super.initState();
    _authController.checkTokenValidity();
  }
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        scrollBehavior: _getScrollBehavior(),
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              Obx(
                () {
                  if (_authController.tokenValidity.value == TokenValidity.loading) {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (_authController.tokenValidity.value == TokenValidity.valid) {
                    return MainLayout();
                  } else {
                    return LoginScreen();
                  }
                },
              ),
              Obx(() {
                if (!Get.find<NetworkController>().isConnected.value) {
                  return Container(
                    color: Colors.black.withOpacity(0.5),
                  );
                }
                return SizedBox.shrink();
              }),
            ],
          ),
        ));
  }

  ScrollBehavior _getScrollBehavior() {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return NoBounceBehavior();
      case TargetPlatform.android:
        return NoGlowBehavior();
      default:
        return const MaterialScrollBehavior();
    }
  }
}

class NoBounceBehavior extends ScrollBehavior {
  Widget buildViewportChrome(
      BuildContext context, Widget child, AxisDirection axisDirection) {
    return child;
  }
}

class NoGlowBehavior extends ScrollBehavior {
  Widget buildViewportChrome(
      BuildContext context, Widget child, AxisDirection axisDirection) {
    return child;
  }
}
