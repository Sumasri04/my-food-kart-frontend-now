import 'package:sixam_mart/features/coupon/controllers/coupon_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/not_logged_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/web_page_title_widget.dart';
import 'package:sixam_mart/features/coupon/widgets/coupon_card_widget.dart';
import '../../../util/styles.dart';
import '../PromoCashbackCardWidget.dart';

class CouponScreen extends StatefulWidget {
  const CouponScreen({super.key});

  @override
  State<CouponScreen> createState() => _CouponScreenState();
}

class _CouponScreenState extends State<CouponScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    initCall();
  }

  void initCall() {
    if (AuthHelper.isLoggedIn()) {
      Get.find<CouponController>().getCouponList();
      Get.find<CouponController>().promoCasebackListApi();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar:  CustomAppBar(title: 'coupon'.tr),
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      body: isLoggedIn
          ? GetBuilder<CouponController>(builder: (couponController) {
        final couponList = couponController.couponList;
        final promoList = couponController.promoCasebackList;

        if (couponList == null && promoList == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            WebScreenTitleWidget(title: 'Coupons & Promos'.tr),

            /// ========== Tab Bar ==========
            TabBar(
              controller: _tabController,
              labelColor: Theme.of(context).colorScheme.primary,
              unselectedLabelColor:
              Theme.of(context).colorScheme.onSurface,
              indicatorColor: Theme.of(context).colorScheme.primary,
              tabs: [
                Tab(text: 'Coupons'.tr),
                Tab(text: 'Promo Cashback'.tr),
              ],
            ),

            /// ========== Tab Bar Views ==========
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  /// ========== Coupons Tab ==========
                  RefreshIndicator(
                    onRefresh: () async {
                      await couponController.getCouponList();
                    },
                    child: couponList != null && couponList.isNotEmpty
                        ? GridView.builder(
                      padding: const EdgeInsets.all(
                          Dimensions.paddingSizeLarge),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                        ResponsiveHelper.isDesktop(context)
                            ? 3
                            : ResponsiveHelper.isTab(context)
                            ? 2
                            : 1,
                        mainAxisSpacing:
                        Dimensions.paddingSizeSmall,
                        crossAxisSpacing:
                        Dimensions.paddingSizeSmall,
                        childAspectRatio:
                        ResponsiveHelper.isMobile(context)
                            ? 3
                            : 3,
                      ),
                      itemCount: couponList.length,
                      itemBuilder: (context, index) {
                        final coupon = couponList[index];
                        return InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(
                                text: coupon.code ?? ""));
                            showCustomSnackBar(
                                'Coupon code copied!',
                                isError: false);
                          },
                          child: CouponCardWidget(
                            coupon: coupon,
                            index: index,
                          ),
                        );
                      },
                    )
                        : NoDataScreen(text: 'No Coupons Found'),
                  ),

                  /// ========== Promo Cashback Tab ==========
                  RefreshIndicator(
                    onRefresh: () async {
                      await couponController.promoCasebackListApi();
                    },
                    child: promoList != null && promoList.isNotEmpty
                        ? GridView.builder(
                      padding: const EdgeInsets.all(
                          Dimensions.paddingSizeLarge),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                        ResponsiveHelper.isDesktop(context)
                            ? 3
                            : ResponsiveHelper.isTab(context)
                            ? 2
                            : 1,
                        mainAxisSpacing:
                        Dimensions.paddingSizeSmall,
                        crossAxisSpacing:
                        Dimensions.paddingSizeSmall,
                        childAspectRatio:
                        ResponsiveHelper.isMobile(context)
                            ? 3
                            : 3,
                      ),
                      itemCount: promoList.length,
                      itemBuilder: (context, index) {
                        final cashback = promoList[index];
                        return PromoCashbackCardWidget(
                          cashback: cashback,
                          index: index,
                        );
                      },
                    )
                        : NoDataScreen(text: 'No Promo Cashback Found'),
                  ),
                ],
              ),
            ),
          ],
        );
      })
          : NotLoggedInScreen(
        callBack: (bool value) {
          initCall();
          setState(() {});
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
