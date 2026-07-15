import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/features/wallet/widgets/add_fund_dialogue_widget.dart';

class PromoCardWidget extends StatelessWidget {
  final JustTheController tooltipController;
  const PromoCardWidget({super.key, required this.tooltipController});

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);

    return GetBuilder<ProfileController>(
      builder: (profileController) {
        // final promoBalance = profileController.userInfoModel?.promoBalance ?? 0; // 👈 promo balance use

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isDesktop) const SizedBox(height: Dimensions.paddingSizeSmall),

            Container(
              padding: EdgeInsets.all(isDesktop ? 35 : Dimensions.paddingSizeExtraLarge),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                color: Theme.of(context).primaryColor,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'promo_amount'.tr,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).cardColor,
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeSmall),

                  Row(
                    children: [
                      Text(
                        "12",
                        // PriceConverter.convertPrice(promoBalance), // 👈 promoBalance instead of walletBalance
                        textDirection: TextDirection.ltr,
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeOverLarge,
                          color: Theme.of(context).cardColor,
                        ),
                      ),
                      const SizedBox(width: Dimensions.paddingSizeSmall),

                      JustTheTooltip(
                        backgroundColor: Colors.black87,
                        controller: tooltipController,
                        preferredDirection: AxisDirection.right,
                        tailLength: 14,
                        tailBaseWidth: 20,
                        content: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'promo_cash_info'.tr, // 👈 new translation key
                            style: robotoRegular.copyWith(color: Colors.white),
                          ),
                        ),
                        child: InkWell(
                          onTap: () => tooltipController.showTooltip(),
                          child: Icon(Icons.info_outline, color: Theme.of(context).cardColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (!isDesktop) const SizedBox(height: Dimensions.paddingSizeSmall),
            if (isDesktop) const SizedBox(height: Dimensions.paddingSizeDefault),

            if (isDesktop)
              Text('how_to_use'.tr,
                  style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),

            if (isDesktop) const SizedBox(height: Dimensions.paddingSizeDefault),

            if (isDesktop) const WalletStepper(), // optional
          ],
        );
      },
    );
  }
}


class WalletStepper extends StatelessWidget {
  const WalletStepper({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
                height: 15,
                width: 15,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2)
                ),
              ),

              Expanded(
                child: VerticalDivider(
                  thickness: 3,
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.30),
                ),
              ),

              Container(
                height: 15,
                width: 15,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2)
                ),
              ),

              Expanded(
                child: VerticalDivider(
                  thickness: 3,
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.30),
                ),
              ),

              Container(
                height: 15,
                width: 15,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2)
                ),
              ),

              Expanded(
                child: VerticalDivider(
                  thickness: 3,
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.30),
                ),
              ),

              Container(
                height: 15,
                width: 15,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2)
                ),
              ),
            ],
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('earn_money_to_your_wallet_by_completing_the_offer_challenged'.tr, style: robotoRegular),
                Text('convert_your_loyalty_points_into_wallet_money'.tr, style: robotoRegular),
                Text('amin_also_reward_their_top_customers_with_wallet_money'.tr, style: robotoRegular),
                Text('send_your_wallet_money_while_order'.tr, style: robotoRegular),
              ],
            ),
          ),

        ],
      ),
    );
  }
}

