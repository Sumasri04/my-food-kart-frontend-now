import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/controllers/theme_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';

class PromoCashbackCardWidget extends StatelessWidget {
  final dynamic cashback;
  final int index;

  const PromoCashbackCardWidget({
    super.key,
    required this.cashback,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final themeController = Get.find<ThemeController>();
    final isLtr = Get.find<LocalizationController>().isLtr;

    return Stack(
      children: [
        // Background coupon image
        ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          child: Transform.rotate(
            angle: isLtr ? 0 : pi,
            child: Image.asset(
              themeController.darkTheme ? Images.couponBgDark : Images.couponBgLight,
              height: ResponsiveHelper.isMobilePhone() ? 120 : 140,
              width: size.width,
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Content overlay
        Container(
          height: ResponsiveHelper.isMobilePhone() ? 110 : 140,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          child: Row(
            children: [
              // Left section with icon and cashback
              SizedBox(
                width: ResponsiveHelper.isDesktop(context) ? 150 : size.width * 0.3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      Images.money,
                      height: 25,
                      width: 25,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Text(
                      '${cashback["caseback_amount"]?.toString() ?? "0"}${cashback["caseback_type"] == "percentage" ? "%" : ""} Cashback',
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Flexible(
                      child: Text(
                        cashback["title"] ?? '',
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              // Right section with details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Title
                    Text(
                      cashback["title"] ?? '',
                      style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    // Validity dates
                    Text(
                      '${DateConverter.stringToReadableString(cashback["start_date"].toString())} to ${DateConverter.stringToReadableString(cashback["end_date"].toString())}',
                      style: robotoRegular.copyWith(
                        color: Theme.of(context).disabledColor,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    // Min purchase
                    Row(
                      children: [
                        Text(
                          '*Min Purchase: ',
                          style: robotoRegular.copyWith(
                            color: Theme.of(context).disabledColor,
                            fontSize: Dimensions.fontSizeExtraSmall,
                          ),
                        ),
                        Text(
                          cashback["min_purchase"]?.toString() ?? "0",
                          style: robotoMedium.copyWith(
                            color: Theme.of(context).disabledColor,
                            fontSize: Dimensions.fontSizeExtraSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
