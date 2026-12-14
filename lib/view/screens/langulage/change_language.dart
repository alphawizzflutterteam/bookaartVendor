import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/localization_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/dashboard_screen.dart';
import 'widget/language_widget.dart';

class ChooseLanguageScreen extends StatefulWidget {
  final bool fromOnboarding;

  const ChooseLanguageScreen({Key? key, this.fromOnboarding = false})
      : super(key: key);

  @override
  State<ChooseLanguageScreen> createState() => _ChooseLanguageScreenState();
}

class _ChooseLanguageScreenState extends State<ChooseLanguageScreen> {
  static const Color _orange = Color(0xFFE67E22);

  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    final localization =
        Provider.of<LocalizationProvider>(context, listen: false);
    _selectedIndex = localization.languageIndex ?? 0;
  }

  Future<void> _onNext() async {
    if (_selectedIndex == null) return;

    final localization =
        Provider.of<LocalizationProvider>(context, listen: false);
    localization.setLanguage(
      Locale(
        AppConstants.languages[_selectedIndex!].languageCode!,
        AppConstants.languages[_selectedIndex!].countryCode,
      ),
      _selectedIndex!,
    );
    await localization.markLanguageChosen();

    if (!mounted) return;

    if (widget.fromOnboarding) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final nextScreen = authProvider.isLoggedIn()
          ? const DashboardScreen()
          : const AuthScreen();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool showBack = !widget.fromOnboarding && Navigator.canPop(context);
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(
                height: 48,
                child: showBack
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back,
                              color: Color(0xFF1A1A1A)),
                        ),
                      )
                    : null,
              ),
              Container(
                width: 96,
                height: 96,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _orange.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(Images.bookaartIconOrange),
              ),
              const SizedBox(height: 10),
              const Text(
                'Bookaart',
                style: TextStyle(
                  color: _orange,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.translate_rounded, color: _orange, size: 24),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      getTranslated('choose_the_language', context) ??
                          'Choose the language',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                getTranslated('language_subtitle', context) ??
                    'Select your preferred language below. This helps us serve you better.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF6B6B6B),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: Consumer<LocalizationProvider>(
                  builder: (context, localization, _) {
                    return ListView.separated(
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: localization.languages.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        return LanguageListTile(
                          languageModel: localization.languages[index],
                          index: index,
                          isSelected: _selectedIndex == index,
                          onTap: () => setState(() => _selectedIndex = index),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    widget.fromOnboarding
                        ? (getTranslated('next', context) ?? 'Next')
                        : (getTranslated('save', context) ?? 'Save'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
