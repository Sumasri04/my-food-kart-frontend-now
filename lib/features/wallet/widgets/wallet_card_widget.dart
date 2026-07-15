import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/features/wallet/widgets/add_fund_dialogue_widget.dart';
import '../controllers/wallet_controller.dart';

class WalletCardWidget extends StatelessWidget {
  final JustTheController tooltipController;
  final JustTheController promoController;

  const WalletCardWidget({
    super.key,
    required this.tooltipController,
    required this.promoController,
  });

  @override
  Widget build(BuildContext context) {
    final ScrollController cardScrollController = ScrollController();
    final splashController = Get.find<SplashController>();

    return GetBuilder<ProfileController>(builder: (profileController) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MyFoodKart Wallet Card
          _WalletCard(
            icon: Icons.store_mall_directory_outlined,
            title: 'My Food Kart Wallet',
            subtitle: 'Use when making payment',
            balance: PriceConverter.convertPrice(
              profileController.userInfoModel!.walletBalance,
            ),
            tooltip: splashController.configModel!.addFundStatus! &&
                    splashController.configModel!.digitalPayment!
                ? JustTheTooltip(
                    backgroundColor: Colors.black87,
                    controller: tooltipController,
                    preferredDirection: AxisDirection.right,
                    tailLength: 14,
                    tailBaseWidth: 20,
                    content: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'If you want to add fund to your wallet then click add fund button'
                            .tr,
                        style: robotoRegular.copyWith(color: Colors.white),
                      ),
                    ),
                    child: InkWell(
                      onTap: () => tooltipController.showTooltip(),
                      child:
                          const Icon(Icons.info_outline, color: Colors.black54),
                    ),
                  )
                : const SizedBox(),
            infoText: 'Add Fund',
            infoColor: Color(0x5f451e66),
            onInfoTap: splashController.configModel!.addFundStatus! &&
                    splashController.configModel!.digitalPayment!
                ? () {
                    Get.dialog(
                      Dialog(
                        insetPadding: EdgeInsets.zero,
                        backgroundColor: Colors.transparent,
                        surfaceTintColor: Colors.transparent,
                        child: SizedBox(
                          width: 500,
                          child: SingleChildScrollView(
                            controller: cardScrollController,
                            child: AddFundDialogueWidget(
                              cardScrollController: cardScrollController,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                : null,
          ),

          const SizedBox(height: 12),

          // Promo Wallet Card
          _WalletCard(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Promo Wallet Balance',
            subtitle: 'Use when placing order',
            balance: GetBuilder<WalletController>(
              builder: (walletController) => Text(
                PriceConverter.convertPrice(
                    walletController.promoWalletBalance),
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeOverLarge,
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            tooltip: JustTheTooltip(
              backgroundColor: Colors.black87,
              controller: promoController,
              preferredDirection: AxisDirection.right,
              tailLength: 14,
              tailBaseWidth: 20,
              content: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Place an order to use up to 50% of your Promo Wallet balance',
                  style: robotoRegular.copyWith(color: Colors.white),
                ),
              ),
              child: InkWell(
                onTap: () => promoController.showTooltip(),
                child: const Icon(Icons.info_outline, color: Colors.black54),
              ),
            ),
            infoText:
                'Place an order to use up to 50% of your Promo Wallet balance',
            infoColor: Color(0x5f451e66),
          ),
        ],
      );
    });
  }
}

class _WalletCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final dynamic balance;
  final Widget tooltip;
  final String infoText;
  final Color infoColor;
  final VoidCallback? onInfoTap;

  const _WalletCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.balance,
    required this.tooltip,
    required this.infoText,
    required this.infoColor,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon, Titles, Balance, Tooltip
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: robotoBold.copyWith(
                            fontSize: Dimensions.fontSizeDefault)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: robotoRegular.copyWith(
                            color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
              Row(
                children: [
                  balance is String
                      ? Text(
                          balance,
                          style: robotoBlack.copyWith(
                            fontSize: Dimensions.fontSizeExtraLarge,
                            color: Colors.black,
                          ),
                        )
                      : balance,
                  const SizedBox(width: 8),
                  tooltip,
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Info Box
          InkWell(
            onTap: onInfoTap,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: infoColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                infoText,
                textAlign: TextAlign.center,
                style: robotoMedium.copyWith(
                  fontSize: 13,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
