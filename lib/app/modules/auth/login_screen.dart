import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../controllers/auth_controller.dart';
import '../../data/api_config.dart';
import '../../theme/app_theme.dart';
import '../../utils/keyboard.dart';
import '../../widgets/common_widgets.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.cardBg,
      // Tapping outside the field closes the keyboard.
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: hideKeyboard,
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Stack(
                children: [
                  Image.asset(
                    "assets/images/Banner.png",
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),

                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        height: 80,
                        child: Image.asset(
                          "assets/images/lifestylelogo.png",
                        ),
                      ),
                    ),
                  ),
                ],
              ),


              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [

                    const SizedBox(height: 30),
                    Text('Welcome',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          letterSpacing: 4,
                        )),
                    const SizedBox(height: 8),
                    Text('Login with your WhatsApp number to continue',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        )),
                    const SizedBox(height: 10),
                    BrandTextField(
                      controller: c.mobileCtrl,
                      hint: 'WhatsApp Number',
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [MobileNumberFormatter()],
                      // The iOS phone pad has no Done key: close it once all
                      // 10 digits are in so "Send OTP" is not hidden.
                      onChanged: (v) {
                        if (v.length == MobileNumberFormatter.length) hideKeyboard();
                      },
                    ),
                    const SizedBox(height: 22),
                    Obx(() => CustomTextButton(
                      label: 'Send OTP',
                      loading: c.isLoading.value,
                      onTap: c.sendOtp,
                    )),
                    const SizedBox(height: 30),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('By continuing you agree to our ',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: AppColors.textSecondary)),
                        _LegalLink('Terms of Use', ApiConfig.termsUrl),
                        Text(' & ',
                            style: GoogleFonts.poppins(
                                fontSize: 11, color: AppColors.textSecondary)),
                        _LegalLink('Privacy Policy', ApiConfig.privacyUrl),
                      ],
                    ),

                  ],
                ),
              ),

              Image.asset("assets/images/Backgraund.png"),

            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable link to a legal page (opens in the browser).
class _LegalLink extends StatelessWidget {
  final String label;
  final String url;
  const _LegalLink(this.label, this.url);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Text(label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.gold,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            )),
      );
}
