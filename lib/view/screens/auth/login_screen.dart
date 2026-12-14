import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/registration_phone_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/dashboard_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/forgetPassword/forget_password_screen.dart';

class SignInWidget extends StatefulWidget {
  const SignInWidget({Key? key}) : super(key: key);

  @override
  SignInWidgetState createState() => SignInWidgetState();
}

class SignInWidgetState extends State<SignInWidget> {
  static const Color _purple = Color(0xFF6236B8);

  TextEditingController? _mobileController;
  TextEditingController? _passwordController;
  GlobalKey<FormState>? _formKeyLogin;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _formKeyLogin = GlobalKey<FormState>();
    _mobileController = TextEditingController();
    _passwordController = TextEditingController();
    final savedMobile =
        Provider.of<AuthProvider>(context, listen: false).getUserEmail();
    if (savedMobile.length == 10) {
      _mobileController!.text =
          '${savedMobile.substring(0, 5)} ${savedMobile.substring(5)}';
    } else {
      _mobileController!.text = savedMobile;
    }
    _passwordController!.text =
        Provider.of<AuthProvider>(context, listen: false).getUserPassword();
  }

  @override
  void dispose() {
    _mobileController!.dispose();
    _passwordController!.dispose();
    super.dispose();
  }

  Future<void> _handleLogin(AuthProvider authProvider) async {
    final mobile = _mobileController!.text.replaceAll(RegExp(r'\s'), '');
    final password = _passwordController!.text.trim();

    if (mobile.isEmpty) {
      showCustomSnackBar(
        getTranslated('enter_mobile_number', context) ?? 'Enter Mobile Number',
        context,
      );
      return;
    }
    if (mobile.length != 10) {
      showCustomSnackBar(
        getTranslated('enter_valid_mobile_number', context) ??
            'Enter Valid Mobile Number',
        context,
      );
      return;
    }
    if (password.isEmpty) {
      showCustomSnackBar(getTranslated('enter_password', context), context);
      return;
    }
    if (password.length < 6) {
      showCustomSnackBar(getTranslated('password_should_be', context), context);
      return;
    }

    final status = await authProvider.login(
      context,
      mobile: mobile,
      password: password,
      isOtpLogin: false,
    );

    if (!mounted) return;

    final responseData = status.response?.data;
    final hasErrors = responseData is Map &&
        responseData['errors'] is List &&
        (responseData['errors'] as List).isNotEmpty;
    final hasToken = responseData is Map &&
        !hasErrors &&
        responseData['token'] != null &&
        responseData['token'].toString().isNotEmpty;

    if (hasToken) {
      if (authProvider.isActiveRememberMe) {
        authProvider.saveUserNumberAndPassword(mobile, password);
      } else {
        authProvider.clearUserEmailAndPassword();
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Form(
          key: _formKeyLogin,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('welcome_back', context) ?? 'Welcome Back!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  getTranslated('login_or_signup_continue', context) ??
                      'Login or signup to continue',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  getTranslated('mobile_number', context) ?? 'Mobile Number',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A4A4A),
                  ),
                ),
                const SizedBox(height: 8),
                _buildPhoneField(),
                const SizedBox(height: 20),
                Text(
                  getTranslated('password', context) ?? 'Password',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF4A4A4A),
                  ),
                ),
                const SizedBox(height: 8),
                _buildPasswordField(),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgetPasswordScreen(),
                        ),
                      );
                    },
                    child: Text(
                      getTranslated('forget_password_q', context) ??
                          'Forget Password?',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _purple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: authProvider.isLoading
                        ? null
                        : () => _handleLogin(authProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purple,
                      disabledBackgroundColor: _purple.withOpacity(0.6),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: authProvider.isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            getTranslated('login', context) ?? 'Login',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegistrationPhoneScreen(),
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9E9E9E),
                        ),
                        children: [
                          TextSpan(
                            text:
                                "${getTranslated('dont_have_an_account', context) ?? "Don't have an account?"} ",
                          ),
                          TextSpan(
                            text: getTranslated('signup', context) ?? 'Sign Up',
                            style: const TextStyle(
                              color: _purple,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhoneField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text('🇮🇳', style: TextStyle(fontSize: 18)),
                SizedBox(width: 6),
                Text(
                  '+91',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: Color(0xFF9E9E9E),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 28,
            color: const Color(0xFFE8E8E8),
          ),
          Expanded(
            child: TextField(
              controller: _mobileController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _PhoneNumberFormatter(),
              ],
              decoration: const InputDecoration(
                counterText: '',
                hintText: '00000 00000',
                hintStyle: TextStyle(
                  color: Color(0xFFBDBDBD),
                  fontSize: 15,
                ),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) {
          final authProvider =
              Provider.of<AuthProvider>(context, listen: false);
          if (!authProvider.isLoading) _handleLogin(authProvider);
        },
        decoration: InputDecoration(
          hintText: '••••••••',
          hintStyle: const TextStyle(
            color: Color(0xFFBDBDBD),
            fontSize: 18,
            letterSpacing: 2,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: const Color(0xFFBDBDBD),
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\s'), '');
    if (digits.length > 10) {
      return oldValue;
    }

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 5) buffer.write(' ');
      buffer.write(digits[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
