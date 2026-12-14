import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/lable_textfeild.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  static const Color _purple = Color(0xFF6236B8);

  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleChangePassword() async {
    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (currentPassword.isEmpty) {
      showCustomSnackBar('Current password is required', context);
      return;
    }
    if (newPassword.isEmpty) {
      showCustomSnackBar(
        getTranslated('PASSWORD_MUST_BE_REQUIRED', context) ??
            'New password is required',
        context,
      );
      return;
    }
    if (newPassword.length < 6) {
      showCustomSnackBar(
        getTranslated('password_be_at_least', context) ??
            'Password must be at least 6 characters',
        context,
      );
      return;
    }
    if (confirmPassword.isEmpty) {
      showCustomSnackBar(
        getTranslated('confirm_password_is_required', context) ??
            'Confirm password is required',
        context,
      );
      return;
    }
    if (newPassword != confirmPassword) {
      showCustomSnackBar(
        getTranslated('password_did_not_match', context) ??
            'Passwords do not match',
        context,
      );
      return;
    }
    if (currentPassword == newPassword) {
      showCustomSnackBar(
        'New password must be different from current password',
        context,
      );
      return;
    }

    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final phone = profileProvider.userInfoModel?.phone;

    // The server verifies the current password, validates the new one and
    // saves it hashed (POST /api/v3/seller/change-password).
    final response = await profileProvider.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    if (!mounted) return;

    if (response.isSuccess) {
      // The server issues a fresh token (other sessions are signed out);
      // keep this session logged in with it.
      final newToken = profileProvider.changedPasswordToken;
      if (newToken != null && newToken.isNotEmpty) {
        await authProvider.authRepo!.saveUserToken(newToken);
      }
      if (!mounted) return;
      if (authProvider.isActiveRememberMe && phone != null && phone.isNotEmpty) {
        authProvider.saveUserNumberAndPassword(phone, newPassword);
      }
      showCustomSnackBar(
        getTranslated('password_changed_successfully', context) ??
            'Password changed successfully',
        context,
        isError: false,
      );
      Navigator.pop(context);
    } else {
      showCustomSnackBar(
        response.message ?? 'Failed to change password',
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1A1A)),
        ),
        title: Text(
          getTranslated('change_password', context) ?? 'Change Password',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledTextField(
                        label: 'Current Password',
                        hint: '••••••••',
                        controller: _currentPasswordController,
                        obSecure: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: 'New Password',
                        hint: '••••••••',
                        controller: _newPasswordController,
                        obSecure: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: 'Confirm Password',
                        hint: '••••••••',
                        controller: _confirmPasswordController,
                        obSecure: true,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 12),
                      // GestureDetector(
                      //   onTap: () {
                      //     Navigator.push(
                      //       context,
                      //       MaterialPageRoute(
                      //         builder: (_) => const ForgetPasswordScreen(),
                      //       ),
                      //     );
                      //   },
                      //   child: const Text(
                      //     'Forget Password?',
                      //     style: TextStyle(
                      //       fontSize: 14,
                      //       fontWeight: FontWeight.w600,
                      //       color: _purple,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
              Consumer<ProfileProvider>(
                builder: (context, profile, _) {
                  return SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: profile.isChangingPassword
                          ? null
                          : _handleChangePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _purple,
                        disabledBackgroundColor: _purple.withOpacity(0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: profile.isChangingPassword
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              getTranslated('change_password', context) ??
                                  'Change Password',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
