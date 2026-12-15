import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/datasource/remote/dio/dio_client.dart';
import 'package:sixvalley_vendor_app/data/model/response/language_model.dart';
import 'package:sixvalley_vendor_app/di_container.dart' as di;
import 'package:sixvalley_vendor_app/utill/app_constants.dart';

class LocalizationProvider extends ChangeNotifier {
  final SharedPreferences? sharedPreferences;

  LocalizationProvider({required this.sharedPreferences}) {
    _loadCurrentLanguage();
  }

  int? _languageIndex;
  Locale _locale = Locale(AppConstants.languages[0].languageCode!, AppConstants.languages[0].countryCode);
  bool _isLtr = true;
  bool _languageChosen = false;

  Locale get locale => _locale;
  bool get isLtr => _isLtr;
  int? get languageIndex => _languageIndex;
  bool get isLanguageChosen => _languageChosen;

  List<LanguageModel> _languages = [];
  List<LanguageModel> get languages => _languages;

  void setLanguage(Locale locale, int index) {
    _locale = locale;
    _languageIndex = index;
    _isLtr = true;
    _saveLanguage(_locale);
    try {
      di.sl<DioClient>().updateHeader(lang: locale.languageCode);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> markLanguageChosen() async {
    _languageChosen = true;
    await sharedPreferences!.setBool(AppConstants.languageChosen, true);
    notifyListeners();
  }

  _loadCurrentLanguage() async {
    _languageChosen = sharedPreferences!.getBool(AppConstants.languageChosen) ?? false;
    _locale = Locale(
      sharedPreferences!.getString(AppConstants.languageCode) ?? AppConstants.languages[0].languageCode!,
      sharedPreferences!.getString(AppConstants.countryCode) ?? AppConstants.languages[0].countryCode,
    );
    for (int index = 0; index < AppConstants.languages.length; index++) {
      if (AppConstants.languages[index].languageCode == _locale.languageCode) {
        _languageIndex = index;
        break;
      }
    }
    _isLtr = true;
    _languages = [];
    _languages.addAll(AppConstants.languages);
    notifyListeners();
  }

  _saveLanguage(Locale locale) async {
    sharedPreferences!.setString(AppConstants.languageCode, locale.languageCode);
    sharedPreferences!.setString(AppConstants.countryCode, locale.countryCode!);
  }
}
