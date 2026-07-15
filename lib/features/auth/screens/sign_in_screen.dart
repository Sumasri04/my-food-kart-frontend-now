import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/features/auth/widgets/sign_in/sign_in_view.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import '../../../helper/address_helper.dart';
import '../../../util/app_constants.dart';
import '../../splash/controllers/splash_controller.dart';
import '../controllers/auth_controller.dart';

class SignInScreen extends StatefulWidget {
  final bool exitFromApp;
  final bool backFromThis;
  final bool fromNotification;
  final bool fromResetPassword;

  const SignInScreen({
    super.key,
    required this.exitFromApp,
    required this.backFromThis,
    this.fromNotification = false,
    this.fromResetPassword = false,
  });

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  bool _canExit = GetPlatform.isWeb ? true : false;
  late Future<String> loginImageUrl;

  @override
  void initState() {
    super.initState();
    loginImageUrl = fetchLoginImage();
  }


  Future<String> fetchLoginImage() async {
    try {
      final response = await http.get(Uri.parse('${AppConstants.baseUrl}/api/v1/login-page/image'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['image_url'] ?? '';
      } else {
        throw Exception('Failed to load login image');
      }
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        if (widget.fromNotification || widget.fromResetPassword) {
          Navigator.pushNamed(context, RouteHelper.getInitialRoute());
        } else if (widget.exitFromApp) {
          if (_canExit) {
            if (GetPlatform.isAndroid) {
              SystemNavigator.pop();
            } else if (GetPlatform.isIOS) {
              exit(0);
            } else {
              Navigator.pushNamed(context, RouteHelper.getInitialRoute());
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('back_press_again_to_exit'.tr, style: const TextStyle(color: Colors.white)),
                behavior: SnackBarBehavior.floating,
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
                margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              ),
            );
            _canExit = true;
            Timer(const Duration(seconds: 2), () => _canExit = false);
          }
        }
      },
      child: Scaffold(
        backgroundColor: ResponsiveHelper.isDesktop(context) ? Colors.transparent : Theme.of(context).cardColor,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        body: Stack(
          children: [
            FutureBuilder<String>(
              future: loginImageUrl,
              builder: (context, snapshot) {
                Widget placeholder = Image.asset(
                  Images.logo,
                  fit: BoxFit.cover,
                );

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return placeholder;
                } else if (snapshot.hasError || snapshot.data == null || snapshot.data!.isEmpty) {
                  return placeholder;
                } else {
                  return Image.network(
                    snapshot.data!,
                    width: double.infinity,
                    // height: 550,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return placeholder;
                    },
                    errorBuilder: (context, error, stackTrace) => placeholder,
                  );
                }
              },
            ),


            if (!widget.exitFromApp)
              Positioned(
                top: 60,
                left: 10,
                child: GestureDetector(
                  onTap: () {
                    if (widget.fromNotification || widget.fromResetPassword) {
                      Navigator.pushNamed(context, RouteHelper.getInitialRoute());
                    } else {
                      Get.back();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                  ),
                ),
              ),

            // Skip button (for exitFromApp)
            if (widget.exitFromApp)
              Positioned(
                top: 60,
                right: 20,
                child: GestureDetector(
                  onTap: () async {
                    LocationPermission permission = await Geolocator.checkPermission();
                    if (permission == LocationPermission.denied) {
                      permission = await Geolocator.requestPermission();
                    }
                    if (permission == LocationPermission.deniedForever) {
                      Get.snackbar(
                        'Permission Required',
                        'Please enable location permission from app settings.',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      await Geolocator.openAppSettings();
                      return;
                    }
                    if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
                      _configureToRouteInitialPage();
                      await Get.find<AuthController>().guestLogin();
                      Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true));
                    } else {
                      Get.snackbar(
                        'Permission Denied',
                        'Location permission is required to continue.',
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                  child: Container(
                    alignment: Alignment.center,
                    height: 30,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "Skip",
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ),

            Container(
              margin: EdgeInsets.only(top: MediaQuery.of(context).size.height / 2.5),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(20),
                  topLeft: Radius.circular(20),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (ResponsiveHelper.isDesktop(context))
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.clear),
                        ),
                      ),
                    const SizedBox(height: Dimensions.paddingSizeExtremeLarge),
                    SignInView(
                      exitFromApp: widget.exitFromApp,
                      backFromThis: widget.backFromThis,
                      fromResetPassword: widget.fromResetPassword,
                      isOtpViewEnable: (v) {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _configureToRouteInitialPage() async {
    Get.find<SplashController>().disableIntro();
    await Get.find<AuthController>().guestLogin();
    if (AddressHelper.getUserAddressFromSharedPref() != null) {
      Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true));
    }
  }
}
