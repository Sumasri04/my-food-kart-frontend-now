import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:sixam_mart/common/widgets/address_widget.dart';
import 'package:sixam_mart/common/widgets/no_internet_screen.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/features/address/controllers/address_controller.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/location/screens/pick_map_screen.dart';
import 'package:sixam_mart/features/location/screens/web_landing_page.dart';

class AccessLocationScreen extends StatefulWidget {
  final bool fromSignUp;
  final bool fromHome;
  final String? route;
  const AccessLocationScreen({
    super.key,
    required this.fromSignUp,
    required this.fromHome,
    required this.route,
  });

  @override
  State<AccessLocationScreen> createState() => _AccessLocationScreenState();
}

class _AccessLocationScreenState extends State<AccessLocationScreen>
    with SingleTickerProviderStateMixin {
  bool _canExit = GetPlatform.isWeb ? true : false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    if (AuthHelper.isLoggedIn()) {
      Get.find<AddressController>().getAddressList();
    }

    checkInternet();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void checkInternet() async {
    final List<ConnectivityResult> connectivityResult =
    await (Connectivity().checkConnectivity());
    bool isConnected = connectivityResult.contains(ConnectivityResult.wifi) ||
        connectivityResult.contains(ConnectivityResult.mobile);
    if (!isConnected) {
      Get.offAll(() => const NoInternetScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) async {
        if (_canExit) {
          if (GetPlatform.isAndroid) {
            SystemNavigator.pop();
          } else if (GetPlatform.isIOS) {
            exit(0);
          } else {
            Navigator.pushNamed(context, RouteHelper.getInitialRoute());
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('back_press_again_to_exit'.tr,
                style: const TextStyle(color: Colors.white)),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          ));
          _canExit = true;
          Timer(const Duration(seconds: 2), () {
            _canExit = false;
          });
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(title: 'set_location'.tr, backButton: widget.fromHome),
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: ResponsiveHelper.isDesktop(context)
                ? EdgeInsets.zero
                : const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: GetBuilder<AddressController>(builder: (locationController) {
              bool isLoggedIn = AuthHelper.isLoggedIn();
              return (ResponsiveHelper.isDesktop(context) &&
                  AddressHelper.getUserAddressFromSharedPref() == null)
                  ? WebLandingPage(
                fromSignUp: widget.fromSignUp,
                fromHome: widget.fromHome,
                route: widget.route,
              )
                  : isLoggedIn
                  ? _buildLoggedInView(locationController)
                  : _buildGuestView();
            }),
          ),
        ),
      ),
    );
  }

  // 🔥 Logged In View with Saved Addresses
  Widget _buildLoggedInView(AddressController locationController) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: FooterView(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    mainAxisAlignment: (locationController.addressList != null &&
                        locationController.addressList!.isNotEmpty)
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      // Header Section
                      if (locationController.addressList != null &&
                          locationController.addressList!.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: ResponsiveHelper.isDesktop(context)
                                ? Dimensions.paddingSizeLarge
                                : 0,
                            vertical: Dimensions.paddingSizeDefault,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'saved_addresses'.tr,
                                style: robotoBold.copyWith(
                                  fontSize: Dimensions.fontSizeExtraLarge,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'select_delivery_address'.tr,
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Address List
                      locationController.addressList != null
                          ? locationController.addressList!.isNotEmpty
                          ? ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(
                          horizontal: ResponsiveHelper.isDesktop(context)
                              ? 0
                              : Dimensions.paddingSizeExtraSmall,
                        ),
                        itemCount: locationController.addressList!.length,
                        itemBuilder: (context, index) {
                          return Center(
                            child: Container(
                              width: 700,
                              margin: const EdgeInsets.only(
                                bottom: Dimensions.paddingSizeDefault,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  Dimensions.radiusDefault,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: AddressWidget(
                                address:
                                locationController.addressList![index],
                                fromAddress: false,
                                onTap: () {
                                  Get.dialog(const CustomLoaderWidget(),
                                      barrierDismissible: false);
                                  AddressModel address = locationController
                                      .addressList![index];
                                  Get.find<LocationController>()
                                      .saveAddressAndNavigate(
                                    address,
                                    widget.fromSignUp,
                                    widget.route,
                                    widget.route != null,
                                    ResponsiveHelper.isDesktop(context),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      )
                          : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_off_outlined,
                              size: 80,
                              color: Theme.of(context)
                                  .disabledColor
                                  .withOpacity(0.5),
                            ),
                            const SizedBox(height: Dimensions.paddingSizeDefault),
                            Text(
                              'no_saved_address_found'.tr,
                              style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ],
                        ),
                      )
                          : const Center(child: CircularProgressIndicator()),

                      const SizedBox(height: Dimensions.paddingSizeLarge),

                      ResponsiveHelper.isDesktop(context)
                          ? BottomButton(
                          fromSignUp: widget.fromSignUp, route: widget.route)
                          : const SizedBox(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ResponsiveHelper.isDesktop(context)
            ? const SizedBox()
            : BottomButton(fromSignUp: widget.fromSignUp, route: widget.route),
      ],
    );
  }

  // 🔥 Guest View with Location Access Prompt
  Widget _buildGuestView() {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: FooterView(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SizedBox(
                width: 700,
                child: Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Illustration with enhanced styling
                      Container(
                        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.05),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          Images.deliveryLocation,
                          height: 200,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                      // Main Title
                      Text(
                        'find_stores_and_items'.tr.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeOverLarge,
                          letterSpacing: 1.0,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      // Subtitle
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeLarge,
                        ),
                        child: Text(
                          'by_allowing_location_access'.tr,
                          textAlign: TextAlign.center,
                          style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: Theme.of(context).hintColor,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                      // Feature List
                      _buildFeatureItem(
                        context,
                        Icons.store_outlined,
                        'discover_nearby_stores'.tr,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _buildFeatureItem(
                        context,
                        Icons.delivery_dining_outlined,
                        'accurate_delivery_estimates'.tr,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeDefault),
                      _buildFeatureItem(
                        context,
                        Icons.local_offer_outlined,
                        'location_based_offers'.tr,
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                      // Action Buttons
                      Padding(
                        padding: ResponsiveHelper.isWeb()
                            ? EdgeInsets.zero
                            : const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                        ),
                        child: BottomButton(
                          fromSignUp: widget.fromSignUp,
                          route: widget.route,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 Feature Item Widget
  Widget _buildFeatureItem(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Text(
              text,
              style: robotoMedium.copyWith(
                fontSize: Dimensions.fontSizeDefault,
              ),
            ),
          ),
          Icon(
            Icons.check_circle,
            color: Theme.of(context).primaryColor,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class BottomButton extends StatelessWidget {
  final bool fromSignUp;
  final String? route;
  const BottomButton({super.key, required this.fromSignUp, required this.route});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 700,
        child: Column(
          children: [
            // 🔥 Use Current Location Button - Enhanced
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CustomButton(
                buttonText: 'use_current_location'.tr,
                icon: Icons.my_location,
                fontSize: Dimensions.fontSizeDefault,
                height: 56,
                radius: Dimensions.radiusDefault,
                isBold: true,
                onPressed: () async {
                  Get.find<LocationController>().checkPermission(() async {
                    Get.dialog(const CustomLoaderWidget(), barrierDismissible: false);

                    // Get full address
                    AddressModel address =
                    await Get.find<LocationController>().getCurrentLocation(true);

                    // Make a short/compact address
                    String fullAddress = address.address ?? '';
                    String shortAddress = fullAddress;
                    if (fullAddress.contains(',')) {
                      List<String> parts =
                      fullAddress.split(',').map((e) => e.trim()).toList();
                      if (parts.length >= 3) {
                        shortAddress = '${parts[0]}, ${parts[1]}, ${parts.last}';
                      } else if (parts.length == 2) {
                        shortAddress = '${parts[0]}, ${parts[1]}';
                      } else {
                        shortAddress = parts[0];
                      }
                    }
                    address.address = shortAddress;

                    // Get zone info
                    ZoneResponseModel response =
                    await Get.find<LocationController>().getZone(
                      address.latitude,
                      address.longitude,
                      false,
                    );

                    if (response.isSuccess) {
                      Get.find<LocationController>().saveAddressAndNavigate(
                        address,
                        fromSignUp,
                        route,
                        route != null,
                        ResponsiveHelper.isDesktop(Get.context),
                      );
                    } else {
                      Get.back();
                      if (ResponsiveHelper.isDesktop(Get.context)) {
                        showGeneralDialog(
                          context: Get.context!,
                          pageBuilder: (_, __, ___) {
                            return SizedBox(
                              height: 300,
                              width: 300,
                              child: PickMapScreen(
                                fromSignUp: fromSignUp,
                                canRoute: route != null,
                                fromAddAddress: false,
                                route: route ?? RouteHelper.accessLocation,
                              ),
                            );
                          },
                        );
                      } else {
                        Get.toNamed(RouteHelper.getPickMapRoute(
                            route ?? RouteHelper.accessLocation, route != null));
                        showCustomSnackBar(
                            'service_not_available_in_current_location'.tr);
                      }
                    }
                  });
                },
              ),
            ),

            const SizedBox(height: Dimensions.paddingSizeDefault),

            // Divider with "OR"
            Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Theme.of(context).disabledColor.withOpacity(0.3),
                    thickness: 1,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                  ),
                  child: Text(
                    'or'.tr,
                    style: robotoMedium.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: Theme.of(context).disabledColor.withOpacity(0.3),
                    thickness: 1,
                  ),
                ),
              ],
            ),

            const SizedBox(height: Dimensions.paddingSizeDefault),

            // 🔥 Set from Map Button - Enhanced Outline Button
            Container(
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                border: Border.all(
                  width: 2,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    if (ResponsiveHelper.isDesktop(Get.context)) {
                      showGeneralDialog(
                        context: Get.context!,
                        pageBuilder: (_, __, ___) {
                          return SizedBox(
                            height: 300,
                            width: 300,
                            child: PickMapScreen(
                              fromSignUp: fromSignUp,
                              canRoute: route != null,
                              fromAddAddress: false,
                              route: route ?? RouteHelper.accessLocation,
                            ),
                          );
                        },
                      );
                    } else {
                      Get.toNamed(RouteHelper.getPickMapRoute(
                        route ??
                            (fromSignUp
                                ? RouteHelper.signUp
                                : RouteHelper.accessLocation),
                        route != null,
                      ));
                    }
                  },
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        color: Theme.of(context).primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                      Text(
                        'set_from_map'.tr,
                        textAlign: TextAlign.center,
                        style: robotoBold.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontSize: Dimensions.fontSizeDefault,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
