import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/cart/controllers/cart_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/common/controllers/theme_controller.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/notification_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/theme/dark_theme.dart';
import 'package:sixam_mart/theme/light_theme.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/messages.dart';
import 'package:sixam_mart/features/home/widgets/cookies_view.dart';
import 'package:url_strategy/url_strategy.dart';
import 'features/location/controllers/location_controller.dart';
import 'helper/get_di.dart' as di;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (ResponsiveHelper.isMobilePhone()) {
    HttpOverrides.global = MyHttpOverrides();
  }
  setPathUrlStrategy();

  // ---------------- Firebase Initialization ----------------
  try {
    if (Firebase.apps.isEmpty) {
      if (GetPlatform.isWeb) {
        await Firebase.initializeApp(options: const FirebaseOptions(
            apiKey: "AIzaSyAvLNWt4EbQG2ZXNFMgssUsqZgN2qfN2Oo",
            authDomain: "my-food-kart.firebaseapp.com",
            databaseURL: "https://my-food-kart-default-rtdb.firebaseio.com",
            projectId: "my-food-kart",
            storageBucket: "my-food-kart.firebasestorage.app",
            messagingSenderId: "561809267214",
            appId: "1:561809267214:web:992e19b244b7b1ab983a5f",
            measurementId: "G-23HJX7B0VF"
        ));
      } else if (GetPlatform.isAndroid) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: "AIzaSyAvLNWt4EbQG2ZXNFMgssUsqZgN2qfN2Oo",
            appId: "1:561809267214:android:dbd60207c7263955983a5f",
            messagingSenderId: "561809267214",
            projectId: "my-food-kart",
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
    }
  } catch (e) {
    if (!e.toString().contains("duplicate-app")) {
      rethrow;
    }
  }

  // ---------------- Dependency Injection ----------------
  Map<String, Map<String, String>> languages = await di.init();

  // ---------------- Notifications Setup ----------------
  NotificationBodyModel? body;
  try {
    if (GetPlatform.isMobile) {
      final RemoteMessage? remoteMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (remoteMessage != null) {
        body = NotificationHelper.convertNotification(remoteMessage.data);
      }
      await NotificationHelper.initialize(flutterLocalNotificationsPlugin);
      FirebaseMessaging.onBackgroundMessage(myBackgroundMessageHandler);
    }
  } catch (_) {}

  // ---------------- Facebook Auth Web init ----------------
  if (ResponsiveHelper.isWeb()) {
    await FacebookAuth.instance.webAndDesktopInitialize(
      appId: "380903914182154",
      cookie: true,
      xfbml: true,
      version: "v15.0",
    );
  }

  runApp(MyApp(languages: languages, body: body));
}

// ---------------- Location Permission Helper ----------------
Future<bool> requestLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    return false;
  }
  return permission == LocationPermission.always ||
      permission == LocationPermission.whileInUse;
}

// ---------------- Main App ----------------
class MyApp extends StatefulWidget {
  final Map<String, Map<String, String>>? languages;
  final NotificationBodyModel? body;
  const MyApp({super.key, required this.languages, required this.body});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _route();
    _requestLocationPermission();
  }

  // ---------------- Routing Setup ----------------
  void _route() async {
    if (GetPlatform.isWeb) {
      Get.find<SplashController>().initSharedData();
      if (AddressHelper.getUserAddressFromSharedPref() != null &&
          AddressHelper.getUserAddressFromSharedPref()!.zoneIds == null) {
        Get.find<AuthController>().clearSharedAddress();
      }

      if (!AuthHelper.isLoggedIn() && !AuthHelper.isGuestLoggedIn()) {
        await Get.find<AuthController>().guestLogin();
      }

      if ((AuthHelper.isLoggedIn() || AuthHelper.isGuestLoggedIn()) &&
          Get.find<SplashController>().cacheModule != null) {
        Get.find<CartController>().getCartDataOnline();
      }

      Get.find<SplashController>().getConfigData(
          loadLandingData: (GetPlatform.isWeb &&
              AddressHelper.getUserAddressFromSharedPref() == null),
          fromMainFunction: true);
    }
  }

  // ---------------- Location Permission ----------------

  void _requestLocationPermission() async {
    if (!GetPlatform.isMobile) return;

    await Future.delayed(
        const Duration(milliseconds: 500)); // Wait for UI to settle

    LocationPermission permission = await Geolocator.checkPermission();

    // Case 1: Never asked
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // Case 2: Denied forever
    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        'Permission Required',
        'Location permission is permanently denied. Please enable it from App Settings.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        mainButton: TextButton(
          onPressed: () async {
            await Geolocator.openAppSettings();
          },
          child: const Text('Open Settings',
              style: TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    // Case 3: Granted
    if (permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse) {
      final locationController = Get.find<LocationController>();
      await locationController.getCurrentLocation(false);
    } else {
      // Fallback — maybe user denied recently
      Get.snackbar(
        'Permission denied',
        'Location permission is required for map and address features.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ));

    return GetBuilder<ThemeController>(builder: (themeController) {
      return GetBuilder<LocalizationController>(builder: (localizeController) {
        return GetBuilder<SplashController>(builder: (splashController) {
          return (GetPlatform.isWeb && splashController.configModel == null)
              ? const SizedBox()
              : GetMaterialApp(
                  title: AppConstants.appName,
                  debugShowCheckedModeBanner: false,
                  navigatorKey: Get.key,
                  scrollBehavior: const MaterialScrollBehavior().copyWith(
                    dragDevices: {
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.touch
                    },
                  ),
                  theme: themeController.darkTheme ? dark() : light(),
                  locale: localizeController.locale,
                  translations: Messages(languages: widget.languages),
                  fallbackLocale: Locale(
                      AppConstants.languages[0].languageCode!,
                      AppConstants.languages[0].countryCode),
                  initialRoute: GetPlatform.isWeb
                      ? RouteHelper.getInitialRoute()
                      : RouteHelper.getSplashRoute(widget.body),
                  getPages: RouteHelper.routes,
                  defaultTransition: Transition.topLevel,
                  transitionDuration: const Duration(milliseconds: 500),
                  builder: (BuildContext context, widget) {
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaleFactor: 0.8,
                      ),
                      child: Material(
                        child: Stack(
                          children: [
                            SafeArea(top: false, child: widget!),
                            GetBuilder<SplashController>(
                              builder: (splashController) {
                                if (!splashController.savedCookiesData &&
                                    !splashController.getAcceptCookiesStatus(
                                        splashController.configModel != null
                                            ? splashController
                                                .configModel!.cookiesText!
                                            : '')) {
                                  return ResponsiveHelper.isWeb()
                                      ? const Align(
                                          alignment: Alignment.bottomCenter,
                                          child: CookiesView())
                                      : const SizedBox();
                                } else {
                                  return const SizedBox();
                                }
                              },
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
        });
      });
    });
  }
}

// ---------------- HTTP Overrides ----------------
class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}
