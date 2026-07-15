import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/auth/widgets/condition_check_box_widget.dart';
import 'package:sixam_mart/features/auth/widgets/social_login_widget.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/validate_check.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class OtpLoginWidget extends StatelessWidget {
  final TextEditingController phoneController;
  final FocusNode phoneFocus;
  final String? countryDialCode;
  final Function(CountryCode countryCode)? onCountryChanged;
  final Function() onClickLoginButton;
  final bool socialEnable;

  const OtpLoginWidget({
    super.key,
    required this.phoneController,
    required this.phoneFocus,
    required this.onCountryChanged,
    required this.countryDialCode,
    required this.onClickLoginButton,
    this.socialEnable = true,
  });

  @override
  Widget build(BuildContext context) {
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    final screenHeight = MediaQuery.of(context).size.height;
    return GetBuilder<AuthController>(
      builder: (authController) {
        return Column(
          children: [
            Flex(
              direction: Axis.vertical,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20,),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // 🏷️ Title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15.0),
                        child: Text(
                          'Welcome! Please Log In or Sign Up to Access Your Account'.tr,
                          textAlign: TextAlign.center,
                          style: robotoBlack.copyWith(
                            fontSize: isDesktop ? 26 : 22,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          const Expanded(
                            child: Divider(thickness: 1, color: Colors.black26, endIndent: 10),
                          ),
                          Text(
                            'Log in or sign up'.tr,
                            style: robotoBold.copyWith(
                              fontSize: isDesktop ? 18 : 16,
                              color: Colors.black54,
                            ),
                          ),
                          const Expanded(
                            child: Divider(thickness: 1, color: Colors.black26, indent: 10),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 📞 Phone input
                      CustomTextField(
                        maxLength: 10,
                        titleText: 'xxx-xxx-xxxxx'.tr,
                        controller: phoneController,
                        focusNode: phoneFocus,
                        inputAction: TextInputAction.done,
                        inputType: TextInputType.phone,
                        isPhone: true,
                        onCountryChanged: onCountryChanged,
                        countryDialCode: countryDialCode ??
                            Get.find<LocalizationController>().locale.countryCode,
                        labelText: 'phone'.tr,
                        required: true,
                        validator: (value) =>
                            ValidateCheck.validateEmptyText(value, "please_enter_phone_number".tr),
                      ),
                      const SizedBox(height: 20),

                      // 🔘 Login Button
                      CustomButton(
                        buttonText: 'login'.tr,
                        radius: Dimensions.radiusDefault,
                        isBold: true,
                        isLoading: authController.isLoading,
                        onPressed: onClickLoginButton,
                        fontSize: Dimensions.fontSizeLarge,
                        height: 50,
                        width: double.infinity,
                      ),
                      const SizedBox(height: 20),

                      // 🔹 Or text
                      Text(
                        'or'.tr,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 🌐 Social login
                      if (socialEnable)
                        const SocialLoginWidget(
                          onlySocialLogin: true,
                          showWelcomeText: false,
                        ),

                    ],
                  ),
                ),

              ],

            ),
            SizedBox(height: screenHeight * 1/15),
            const ConditionCheckBoxWidget(forSignUp: false),
          ],
        );
      },
    );
  }
}
