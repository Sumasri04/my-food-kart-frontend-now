import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/wallet/controllers/wallet_controller.dart';
import 'package:sixam_mart/features/wallet/widgets/bonus_banner_widget.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/not_logged_in_screen.dart';
import 'package:sixam_mart/common/widgets/web_page_title_widget.dart';
import 'package:sixam_mart/features/wallet/widgets/wallet_card_widget.dart';
import 'package:sixam_mart/features/wallet/widgets/wallet_history_widget.dart';

class WalletScreen extends StatefulWidget {
  final String? fundStatus;
  final String? token;
  final bool fromNotification;
  const WalletScreen({super.key, this.fundStatus, this.token, this.fromNotification = false});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final ScrollController scrollController = ScrollController();
  final tooltipController = JustTheController();
  final promoController = JustTheController();

  @override
  void initState() {
    super.initState();
    initCall();
  }

  void initCall() {
    if (AuthHelper.isLoggedIn()) {
      final walletController = Get.find<WalletController>();
      final profileController = Get.find<ProfileController>();

      walletController.insertFilterList();
      walletController.getPromoWalletBalance();
      walletController.getPromoWalletHistory();
      walletController.setWalletFilerType('all', isUpdate: false);

      if ((widget.fundStatus == 'success' || widget.fundStatus == 'fail' || widget.fundStatus == 'cancel') &&
          walletController.getWalletAccessToken() != widget.token) {
        Future.delayed(const Duration(seconds: 2), () {
          Get.showSnackbar(GetSnackBar(
            backgroundColor: widget.fundStatus == 'fail' || widget.fundStatus == 'cancel'
                ? Colors.red
                : Colors.green,
            message: widget.fundStatus == 'success'
                ? 'fund_successfully_added_to_wallet'.tr
                : 'fund_not_added_to_wallet'.tr,
            maxWidth: 500,
            duration: const Duration(seconds: 3),
            snackStyle: SnackStyle.FLOATING,
            margin: const EdgeInsets.all(Dimensions.paddingSizeExtremeLarge),
            borderRadius: Dimensions.radiusExtraLarge,
            isDismissible: true,
            dismissDirection: DismissDirection.horizontal,
          ));
        }).then((value) {
          walletController.setWalletAccessToken(widget.token ?? '');
        });
      }

      profileController.getUserInfo();
      walletController.getWalletBonusList(isUpdate: false);
      walletController.getWalletTransactionList('1', false, walletController.type);
      walletController.setOffset(1);

      scrollController.addListener(() {
        if (scrollController.position.pixels == scrollController.position.maxScrollExtent &&
            walletController.transactionList != null &&
            !walletController.isLoading) {
          int pageSize = (walletController.popularPageSize! / 10).ceil();
          if (walletController.offset < pageSize) {
            walletController.setOffset(walletController.offset + 1);
            if (kDebugMode) print('end of the page');
            walletController.showBottomLoader();
            walletController.getWalletTransactionList(
                walletController.offset.toString(), false, walletController.type);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = AuthHelper.isLoggedIn();

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) {
        if (widget.fromNotification) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).cardColor,
        endDrawer: const MenuDrawer(),
        endDrawerEnableOpenDragGesture: false,
        appBar: CustomAppBar(
          title: 'Wallets'.tr,
          backButton: true,
          onBackPressed: () {
            if (widget.fromNotification) {
              Get.offAllNamed(RouteHelper.getInitialRoute());
            } else {
              Get.back();
            }
          },
        ),
        body: GetBuilder<ProfileController>(
          builder: (profileController) {
            if (!isLoggedIn) {
              return NotLoggedInScreen(
                callBack: (value) {
                  initCall();
                  setState(() {});
                },
              );
            }

            if (profileController.userInfoModel == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return SafeArea(
              child: RefreshIndicator(
                onRefresh: () async {
                  final walletController = Get.find<WalletController>();
                  walletController.setWalletFilerType('all');
                  walletController.getWalletTransactionList('1', true, 'all');
                  Get.find<ProfileController>().getUserInfo();
                },
                child: SingleChildScrollView(
                  controller: scrollController,
                  child: Column(
                    children: [
                      WebScreenTitleWidget(title: 'wallet'.tr),
                      FooterView(
                        child: SizedBox(
                          width: Dimensions.webMaxWidth,
                          child: GetBuilder<WalletController>(
                            builder: (walletController) {
                              return DefaultTabController(
                                length: 2,
                                child: Column(
                                  children: [
                                    // Wallet card + TabBar
                                    Padding(
                                      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                                      child: WalletCardWidget(
                                        promoController: promoController ,
                                          tooltipController: tooltipController),
                                    ),
                                    const TabBar(
                                      labelColor: Colors.blue,
                                      unselectedLabelColor: Colors.grey,
                                      tabs: [
                                        Tab(text: 'Wallet History'),
                                        Tab(text: 'Promo Wallet History'),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 600, // adjust or make dynamic
                                      child: TabBarView(
                                        children: [
                                          // Wallet transactions
                                          Padding(
                                            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                                            child: WalletHistoryWidget(),
                                          ),

                                          // Promo wallet history
                                          walletController.promoWalletHistoryList != null &&
                                              walletController.promoWalletHistoryList!.isNotEmpty
                                              ? ListView.builder(
                                            itemCount: walletController.promoWalletHistoryList!.length,
                                            itemBuilder: (context, index) {
                                              final promo = walletController.promoWalletHistoryList![index];

                                              String formattedDate = '';
                                              if (promo['created_at'] != null) {
                                                DateTime dateTime = DateTime.parse(promo['created_at']);
                                                formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
                                              }

                                              return ListTile(
                                                title: Text(promo['transaction_type'] ?? ''),
                                                subtitle: Text(formattedDate),
                                                trailing: Text(
                                                  promo['credit'] != null && promo['credit'] > 0
                                                      ? '+${promo['credit']}'
                                                      : '-${promo['debit'] ?? 0}',
                                                  style: TextStyle(
                                                    color: promo['credit'] != null && promo['credit'] > 0
                                                        ? Colors.green
                                                        : Colors.red,
                                                  ),
                                                ),
                                              );
                                            },
                                          )


                                              : const Center(child: Text('No promo wallet history')),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
