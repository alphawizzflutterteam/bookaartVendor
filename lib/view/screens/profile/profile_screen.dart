import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/registration_form_widgets.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/body/seller_body.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_info.dart';
import 'package:sixvalley_vendor_app/helper/time_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/bank_info_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/base/custom_image.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';
import 'package:sixvalley_vendor_app/view/base/textfeild/lable_textfeild.dart';
import 'package:sixvalley_vendor_app/view/screens/profile/widget/work_video_thumb.dart';

import '../../../provider/shop_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _discriptionController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final TextEditingController shopAddressController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController zipCodeController = TextEditingController();
  TextEditingController stateController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController facebookController = TextEditingController();
  TextEditingController instagramController = TextEditingController();
  TextEditingController youtubeController = TextEditingController();
  TextEditingController websiteController = TextEditingController();

  String? _selectedGender;
  static const List<String> _genderOptions = ['male', 'female', 'other'];
  static const Map<String, String> _genderLabels = {
    'male': 'Male',
    'female': 'Female',
    'other': 'Other',
  };

  static const Color _purple = Color(0xFF6236B8);
  static const Color _orange = Color(0xFFE67E22);
  static const List<String> _videoExtensions = [
    'mp4',
    'mov',
    'avi',
    'mkv',
    'webm',
    '3gp',
  ];
  static const List<String> _workImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
  ];
  static const List<String> _certificateExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
  ];

  TimeOfDay? _slotFrom;
  TimeOfDay? _slotTo;
  bool _availabilityLoaded = false;

  File? file;
  final picker = ImagePicker();
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();
  TextEditingController typeController = TextEditingController();

  void _choose(ImageSource source) async {
    final pickedFile = await picker.pickImage(
        source: source, imageQuality: 50, maxHeight: 500, maxWidth: 500);
    setState(() {
      if (pickedFile != null) {
        file = File(pickedFile.path);
      } else {
        if (kDebugMode) {
          print('No image selected.');
        }
      }
    });
  }

  Future<void> _showSelectionDialog() async {
    final ImageSource? source = await showRegistrationImageSourceSheet(context);
    if (source != null) {
      _choose(source);
    }
  }

  List<File> imageFiles = [];
  List<File> pdfFiles = [];
  List<String> existingWorkImages = [];
  List<String> existingCertificates = [];
  bool _existingPortfolioLoaded = false;
  bool _socialLinksLoaded = false;
  bool _basicFieldsLoaded = false;

  List<File> multipleFiles = [];

  bool _isVideoPath(String path) {
    final clean = path.toLowerCase().split('?').first;
    return _videoExtensions.any((ext) => clean.endsWith('.$ext'));
  }

  Future<void> pickMultipleImages() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: _workImageExtensions,
    );

    if (result == null) return;

    final images = result.paths
        .whereType<String>()
        .where((path) => !_isVideoPath(path))
        .map((path) => File(path))
        .toList();

    setState(() => imageFiles.addAll(images));
  }

  Future<void> pickPdf() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: _certificateExtensions,
    );

    if (result != null) {
      setState(() {
        pdfFiles.addAll(
          result.paths.whereType<String>().map((path) => File(path)),
        );
      });
    }
  }

  DateTime selectedDate = DateTime.now();
  TimeOfDay? selectedTime;

  /// Multi-select weekdays for availability (yyyy-MM-dd keys).
  final Set<String> selectedDateKeys = {};

  List<DateTime> getCurrentWeekDates() {
    DateTime now = DateTime.now();
    int currentWeekday = now.weekday;
    DateTime startOfWeek = now.subtract(Duration(days: currentWeekday - 1));

    return List.generate(
      7,
      (index) => startOfWeek.add(Duration(days: index)),
    );
  }

  _updateUserAccount() async {
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String phoneNumber = _phoneController.text.trim();
    String password0 = _passwordController.text.trim();
    String description = _discriptionController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();
    String type = typeController.text.trim();

    // Basic validations
    if (firstName.isEmpty) {
      showCustomSnackBar(
          getTranslated('enter_first_name', context) ?? 'Enter first name',
          context);
      return;
    } else if (lastName.isEmpty) {
      showCustomSnackBar(
          getTranslated('enter_last_name', context) ?? 'Enter last name',
          context);
      return;
    } else if (_selectedGender == null || _selectedGender!.trim().isEmpty) {
      showCustomSnackBar(
        getTranslated('select_gender', context) ?? 'Please select gender',
        context,
      );
      return;
    } else if (phoneNumber.isEmpty) {
      showCustomSnackBar(getTranslated('enter_phone_number', context), context);
      return;
    } else if (description.isEmpty) {
      showCustomSnackBar(
          getTranslated('enter_about', context) ?? 'Please enter About',
          context);
      return;
    } else if (description.length < AppConstants.aboutMinLength) {
      showCustomSnackBar(
          getTranslated('about_min_length', context) ??
              'About must be at least 10 characters',
          context);
      return;
    } else if ((password0.isNotEmpty && password0.length < 6) ||
        (confirmPassword.isNotEmpty && confirmPassword.length < 6)) {
      showCustomSnackBar(
          getTranslated('password_be_at_least', context), context);
      return;
    } else if (password0 != confirmPassword) {
      showCustomSnackBar(
          getTranslated('password_did_not_match', context), context);
      return;
    }

    // Availability & social links are optional.

    // Upload Work validation
    if (imageFiles.isEmpty && existingWorkImages.isEmpty) {
      showCustomSnackBar(
          getTranslated('upload_at_least_one_work_image', context) ??
              'Please upload at least one work image.',
          context);
      return;
    }

    // Prepare User Info Model
    SellerModel updateUserInfoModel =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel!;
    updateUserInfoModel.fName = firstName;
    updateUserInfoModel.lName = lastName;
    updateUserInfoModel.gender = _selectedGender;
    updateUserInfoModel.phone = phoneNumber;
    updateUserInfoModel.description = description;
    updateUserInfoModel.type = type;
    updateUserInfoModel.address = shopAddressController.text;
    updateUserInfoModel.city = cityController.text;
    updateUserInfoModel.state = stateController.text;
    updateUserInfoModel.area = areaController.text;
    updateUserInfoModel.zipCode = zipCodeController.text;
    updateUserInfoModel.sellerCategoryId =
        Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerCateId;
    updateUserInfoModel.sellerSubCategoryId =
        Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerSubCateId;
    updateUserInfoModel.sellerSubCategoryIds =
        Provider.of<SellerProvider>(context, listen: false)
            .selectedSellerSubCateIds
            .toList();

    String password = _passwordController.text;

    SellerModel bank =
        Provider.of<BankInfoProvider>(context, listen: false).bankInfo!;

    // Prepare SellerBody including the time slots
    List<String> availability = [];
    dateTimeSlots.forEach((date, slots) {
      for (var slot in slots) {
        availability.add(jsonEncode({
          "date": date,
          "from": AppTimeHelper.format(slot.from),
          "to": AppTimeHelper.format(slot.to),
          if (slot.isFullTime) "full_time": true,
        }));
      }
    });
    print("fsrweww ${availability}");
    SellerBody sellerBody = SellerBody(
      sMethod: '_put',
      fName: firstName,
      lName: lastName,
      description: description,
      image: updateUserInfoModel.image,
      bankName: bank.bankName,
      branch: bank.branch,
      holderName: bank.holderName,
      accountNo: bank.accountNo,
      type: type,
      categoryId: Provider.of<SellerProvider>(context, listen: false)
          .selectedSellerCateId,
      subCategoryId: Provider.of<SellerProvider>(context, listen: false)
          .selectedSellerSubCateId,
    );

    // Call the API
    await Provider.of<ProfileProvider>(context, listen: false)
        .updateUserInfo(
      updateUserInfoModel,
      sellerBody,
      file,
      Provider.of<AuthProvider>(context, listen: false).getUserToken(),
      password,
      imageFiles,
      pdfFiles,
      availability,
      facebook: facebookController.text.trim(),
      twitter: '',
      instagram: instagramController.text.trim(),
      youtube: youtubeController.text.trim(),
      website: websiteController.text.trim(),
    )
        .then((response) {
      if (response.isSuccess) {
        Provider.of<ProfileProvider>(context, listen: false).getSellerInfo();
        showCustomSnackBar(getTranslated('updated_successfully', context)!, context, isError: false);
        if (mounted) {
          Navigator.pop(context);
        }
      } else {
        showCustomSnackBar(response.message!, context, isError: true);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final profile = Provider.of<ProfileProvider>(context, listen: false);
      await profile.getSellerInfo();
      if (!mounted) return;
      _loadExistingPortfolio();
      if (!_socialLinksLoaded && profile.userInfoModel != null) {
        _loadSocialLinks(profile.userInfoModel!);
      }
    });

    ///for auto select category
    inIt();
  }

  void _loadExistingPortfolio() {
    final user =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
    if (user == null || _existingPortfolioLoaded) return;

    setState(() {
      existingWorkImages = List<String>.from(user.file ?? []);
      existingCertificates = List<String>.from(user.pdf ?? []);
      _existingPortfolioLoaded = true;

      if (!_availabilityLoaded) {
        _loadAvailabilityFromUser(user);
        _availabilityLoaded = true;
      }
    });

    _loadSocialLinks(user);
  }

  void _loadSocialLinks(SellerModel user) {
    if (_socialLinksLoaded) return;

    String? pick(String key, {List<String> urlHints = const []}) {
      for (final link in user.socialLinks ?? []) {
        final name = (link.name ?? '').toLowerCase();
        final url = (link.link ?? '').trim();
        if (url.isEmpty) continue;
        if (name == key || name.contains(key)) return url;
        for (final hint in urlHints) {
          if (url.toLowerCase().contains(hint)) return url;
        }
      }
      return null;
    }

    final facebook = (user.facebook ?? '').trim().isNotEmpty
        ? user.facebook!.trim()
        : pick('facebook', urlHints: ['facebook.com']);
    final instagram = (user.instagram ?? '').trim().isNotEmpty
        ? user.instagram!.trim()
        : pick('instagram', urlHints: ['instagram.com']);
    final youtube = (user.youtube ?? '').trim().isNotEmpty
        ? user.youtube!.trim()
        : pick('youtube', urlHints: ['youtube.com', 'youtu.be']);
    final website = (user.website ?? '').trim().isNotEmpty
        ? user.website!.trim()
        : pick('website', urlHints: const []);

    if (facebook != null && facebook.isNotEmpty) {
      facebookController.text = facebook;
    }
    if (instagram != null && instagram.isNotEmpty) {
      instagramController.text = instagram;
    }
    if (youtube != null && youtube.isNotEmpty) {
      youtubeController.text = youtube;
    }
    if (website != null && website.isNotEmpty) {
      websiteController.text = website;
    }

    _socialLinksLoaded = true;
    if (mounted) setState(() {});
  }

  void _loadAvailabilityFromUser(SellerModel user) {
    if (user.availability == null || user.availability!.isEmpty) return;

    final weekDates = getCurrentWeekDates();
    final Map<int, TimeRange> byWeekday = {};

    for (final slot in user.availability!) {
      if (slot.from == null || slot.to == null) continue;
      final from = _parseTimeString(slot.from!);
      final to = _parseTimeString(slot.to!);
      if (from == null || to == null) continue;

      final isFullTime = slot.isFullTime ||
          ((slot.from!.toLowerCase().contains('12:00 am') ||
                  slot.from == '00:00' ||
                  slot.from == '0:00') &&
              (slot.to!.toLowerCase().contains('11:59 pm') ||
                  slot.to == '23:59'));

      final weekday = _weekdayFromAvailabilityDate(slot.date);
      if (weekday == null) continue;
      // One slot per weekday.
      byWeekday.putIfAbsent(
        weekday,
        () => TimeRange(from: from, to: to, isFullTime: isFullTime),
      );
    }

    for (final date in weekDates) {
      final slot = byWeekday[date.weekday];
      if (slot == null) continue;
      final key = DateFormat('yyyy-MM-dd').format(date);
      dateTimeSlots[key] = [slot];
      selectedDateKeys.add(key);
    }

    if (selectedDateKeys.isNotEmpty) {
      selectedDateKey = selectedDateKeys.first;
      for (final date in weekDates) {
        if (DateFormat('yyyy-MM-dd').format(date) == selectedDateKey) {
          selectedDate = date;
          break;
        }
      }
    }
    _syncSlotFieldsForSelectedDate();
  }

  int? _weekdayFromAvailabilityDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();

    // Absolute date: 2026-08-07 or 2026-08-07T00:00:00
    try {
      final datePart = value.contains('T') ? value.split('T').first : value;
      final parsed = DateTime.tryParse(datePart);
      if (parsed != null) return parsed.weekday;
    } catch (_) {}

    // Weekday name / short name
    final lower = value.toLowerCase();
    const names = {
      'mon': DateTime.monday,
      'monday': DateTime.monday,
      'tue': DateTime.tuesday,
      'tues': DateTime.tuesday,
      'tuesday': DateTime.tuesday,
      'wed': DateTime.wednesday,
      'wednesday': DateTime.wednesday,
      'thu': DateTime.thursday,
      'thur': DateTime.thursday,
      'thurs': DateTime.thursday,
      'thursday': DateTime.thursday,
      'fri': DateTime.friday,
      'friday': DateTime.friday,
      'sat': DateTime.saturday,
      'saturday': DateTime.saturday,
      'sun': DateTime.sunday,
      'sunday': DateTime.sunday,
    };
    for (final entry in names.entries) {
      if (lower.startsWith(entry.key) || lower == entry.key) {
        return entry.value;
      }
    }

    // Numeric weekday 1-7
    final asInt = int.tryParse(value);
    if (asInt != null && asInt >= 1 && asInt <= 7) return asInt;

    return null;
  }

  void _syncSlotFieldsForSelectedDate() {
    if (selectedDateKeys.isEmpty) {
      _slotFrom = null;
      _slotTo = null;
      return;
    }

    TimeRange? common;
    for (final key in selectedDateKeys) {
      final slots = dateTimeSlots[key];
      if (slots == null || slots.isEmpty) {
        common = null;
        break;
      }
      final slot = slots.first;
      if (common == null) {
        common = slot;
      } else if (!_sameSlot(common, slot)) {
        common = null;
        break;
      }
    }

    if (common == null) {
      _slotFrom = null;
      _slotTo = null;
      return;
    }
    if (common.isFullTime) {
      _slotFrom = const TimeOfDay(hour: 0, minute: 0);
      _slotTo = const TimeOfDay(hour: 23, minute: 59);
    } else {
      _slotFrom = common.from;
      _slotTo = common.to;
    }
  }

  bool _sameSlot(TimeRange a, TimeRange b) {
    if (a.isFullTime && b.isFullTime) return true;
    return a.from.hour == b.from.hour &&
        a.from.minute == b.from.minute &&
        a.to.hour == b.to.hour &&
        a.to.minute == b.to.minute &&
        a.isFullTime == b.isFullTime;
  }

  TimeOfDay? _parseTimeString(String value) => AppTimeHelper.parse(value);

  bool _hasSlotForDate(String dateKey) {
    return (dateTimeSlots[dateKey] ?? []).isNotEmpty;
  }

  bool _ensureDaysSelected() {
    if (selectedDateKeys.isNotEmpty) return true;
    showCustomSnackBar(
      getTranslated('select_at_least_one_day', context) ??
          'Please select at least one day',
      context,
    );
    return false;
  }

  void _toggleDaySelection(DateTime date) {
    final key = DateFormat('yyyy-MM-dd').format(date);
    setState(() {
      if (selectedDateKeys.contains(key)) {
        selectedDateKeys.remove(key);
      } else {
        selectedDateKeys.add(key);
      }
      selectedDate = date;
      selectedDateKey = key;
      if (selectedDateKeys.isNotEmpty &&
          !selectedDateKeys.contains(selectedDateKey)) {
        selectedDateKey = selectedDateKeys.first;
      }
      _syncSlotFieldsForSelectedDate();
    });
  }

  void _applySlotToSelectedDays(TimeRange slot) {
    for (final key in selectedDateKeys) {
      dateTimeSlots[key] = [
        TimeRange(from: slot.from, to: slot.to, isFullTime: slot.isFullTime),
      ];
    }
    _syncSlotFieldsForSelectedDate();
  }

  Future<void> _pickSlotFrom() async {
    if (!_ensureDaysSelected()) return;
    final picked = await AppTimeHelper.showPicker(
      context: context,
      initialTime: _slotFrom ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _slotFrom = picked);
  }

  Future<void> _pickSlotTo() async {
    if (!_ensureDaysSelected()) return;

    final picked = await AppTimeHelper.showPicker(
      context: context,
      initialTime: _slotTo ?? _slotFrom ?? TimeOfDay.now(),
    );
    if (picked == null) return;

    if (_slotFrom == null) {
      showCustomSnackBar(
          getTranslated('select_from_time_first', context) ??
              'Please select From time first',
          context);
      return;
    }

    final fromMin = _slotFrom!.hour * 60 + _slotFrom!.minute;
    final toMin = picked.hour * 60 + picked.minute;
    if (toMin <= fromMin) {
      showCustomSnackBar(
          getTranslated('to_time_must_be_after_from', context) ??
              'To time must be after From time',
          context);
      return;
    }

    setState(() {
      _applySlotToSelectedDays(TimeRange(from: _slotFrom!, to: picked));
    });
  }

  void _addFullTimeSlot() {
    if (!_ensureDaysSelected()) return;
    setState(() {
      _applySlotToSelectedDays(
        TimeRange(
          from: const TimeOfDay(hour: 0, minute: 0),
          to: const TimeOfDay(hour: 23, minute: 59),
          isFullTime: true,
        ),
      );
    });
  }

  String _formatSlotTime(TimeOfDay? time, String placeholder) {
    if (time == null) return placeholder;
    return AppTimeHelper.format(time);
  }

  Future<void> pickTime() async {
    if (!_ensureDaysSelected()) return;

    TimeOfDay? from = await AppTimeHelper.showPicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (from == null) return;

    TimeOfDay? to = await AppTimeHelper.showPicker(
      context: context,
      initialTime: AppTimeHelper.addHours(from, 1),
    );
    if (to == null) return;

    final fromMin = from.hour * 60 + from.minute;
    final toMin = to.hour * 60 + to.minute;

    if (toMin <= fromMin) {
      to = AppTimeHelper.addHours(from, 1);
    }

    setState(() {
      _applySlotToSelectedDays(TimeRange(from: from!, to: to!));
    });
  }

  Future<void> pickTimeRange() async {
    if (!_ensureDaysSelected()) return;

    TimeOfDay? from = await AppTimeHelper.showPicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (from == null) return;

    TimeOfDay? to = await AppTimeHelper.showPicker(
      context: context,
      initialTime: from,
    );

    if (to == null) return;

    final fromMin = from.hour * 60 + from.minute;
    final toMin = to.hour * 60 + to.minute;

    if (toMin <= fromMin) {
      showCustomSnackBar(
          getTranslated('to_time_must_be_after_from', context) ??
              'To time must be after From time',
          context,
          isError: true);
      return;
    }

    setState(() {
      _applySlotToSelectedDays(TimeRange(from: from!, to: to!));
      selectedDateKey = selectedDateKeys.isNotEmpty
          ? selectedDateKeys.first
          : selectedDateKey;
      _syncSlotFieldsForSelectedDate();
    });
  }

  inIt() async {
    var provider = Provider.of<SellerProvider>(context, listen: false);
    var profile = Provider.of<ProfileProvider>(context, listen: false);
    await provider.getSellerCategory(context, 'en');
    if (provider.sellerCategoryList?.isNotEmpty ?? false) {
      provider.sellerCategoryList!.forEach(
        (element) {
          int index = provider.sellerCategoryList!.indexOf(element);

          if (element.id == profile.userInfoModel?.sellerCategoryId) {
            provider.getSellerSubCategoryList(index,
                forUpdate: true,
                id: profile.userInfoModel?.sellerSubCategoryId);
          }
        },
      );
    }
  }

  Map<String, List<TimeRange>> dateTimeSlots = {};
  TimeOfDay? fromTime;
  TimeOfDay? toTime;

  String dateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String getDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String selectedDateKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final weekDates = getCurrentWeekDates();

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
          getTranslated('edit_portfolio', context) ?? 'Basic Details',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      resizeToAvoidBottomInset: true,
      key: _scaffoldKey,
      body: Consumer<ProfileProvider>(
        builder: (context, profile, child) {
          final userInfo = profile.userInfoModel;
          if (userInfo == null) {
            return const Center(
              child: CircularProgressIndicator(color: _purple),
            );
          }
          if (!_existingPortfolioLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadExistingPortfolio();
            });
          } else if (!_socialLinksLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadSocialLinks(userInfo);
            });
          }
          if (!_basicFieldsLoaded) {
            _basicFieldsLoaded = true;
            _firstNameController.text = userInfo.fName ?? '';
            final rawLast = (userInfo.lName ?? '').trim();
            _lastNameController.text =
                (rawLast.isEmpty || rawLast == '.') ? '' : rawLast;
            _selectedGender = _normalizeGender(userInfo.gender);
            _phoneController.text = userInfo.phone ?? '';
            _discriptionController.text = userInfo.description ?? '';
            typeController.text = userInfo.type == null || userInfo.type == ''
                ? 'goods'
                : userInfo.type ?? '';
            shopAddressController.text = userInfo.address ?? '';
            cityController.text = userInfo.city ?? '';
            areaController.text = userInfo.area ?? '';
            zipCodeController.text = userInfo.zipCode ?? '';
            stateController.text = userInfo.state ?? '';
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: _profilePhotoPicker(profile)),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: LabeledTextField(
                              label: getTranslated('first_name', context) ??
                                  'First Name',
                              hint: getTranslated('enter_first_name', context) ??
                                  'Enter first name',
                              controller: _firstNameController,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    AppConstants.nameInputPattern),
                                LengthLimitingTextInputFormatter(
                                    AppConstants.nameMaxLength),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LabeledTextField(
                              label: getTranslated('last_name', context) ??
                                  'Last Name',
                              hint: getTranslated('enter_last_name', context) ??
                                  'Enter last name',
                              controller: _lastNameController,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    AppConstants.nameInputPattern),
                                LengthLimitingTextInputFormatter(
                                    AppConstants.nameMaxLength),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        getTranslated('gender', context) ?? 'Gender',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _styledDropdown<String>(
                        value: _selectedGender,
                        hint: getTranslated('select_gender', context) ??
                            'Select Gender',
                        items: _genderOptions,
                        itemLabels: _genderLabels,
                        onChanged: (value) {
                          setState(() => _selectedGender = value);
                        },
                      ),
                      const SizedBox(height: 20),
                      _buildMultilineField(
                        label: getTranslated('about', context) ?? 'About',
                        hint:
                            getTranslated('enter_dots', context) ?? 'Enter...',
                        controller: _discriptionController,
                        maxLength: AppConstants.aboutMaxLength,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            AppConstants.aboutInputPattern,
                          ),
                          LengthLimitingTextInputFormatter(
                            AppConstants.aboutMaxLength,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: getTranslated('artist_address', context) ??
                            'Artist Address',
                        hint: getTranslated('enter_address', context) ??
                            'Enter Address',
                        controller: shopAddressController,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      LabeledTextField(
                        label: getTranslated('artist_area', context) ??
                            'Artist Area',
                        hint: getTranslated('enter_area', context) ??
                            'Enter Area',
                        controller: areaController,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: LabeledTextField(
                              label: getTranslated('city', context) ?? 'City',
                              hint: getTranslated('enter_city', context) ??
                                  'Enter City',
                              controller: cityController,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: LabeledTextField(
                              label: getTranslated('state', context) ?? 'State',
                              hint: getTranslated('enter_state', context) ??
                                  'Enter State',
                              controller: stateController,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Consumer<SellerProvider>(
                        builder: (context, provider, child) {
                          final categories = provider.sellerCategoryList ?? [];
                          final subCategories =
                              provider.sellerSubCategoryList ?? [];
                          final categoryItems =
                              categories.map((e) => e.id.toString()).toList();
                          final categoryLabels = {
                            for (final e in categories)
                              e.id.toString(): (e.name ?? ''),
                          };
                          final subItems = subCategories
                              .map((e) => e.id.toString())
                              .toList();
                          final subLabels = {
                            for (final e in subCategories)
                              e.id.toString(): (e.name ?? ''),
                          };

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Category
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel(
                                    getTranslated('category', context) ??
                                        'Category',
                                  ),
                                  _styledDropdown<String>(
                                    value: provider.selectedSellerCateId
                                        ?.toString(),
                                    hint: getTranslated('select', context) ??
                                        'Select',
                                    items: categoryItems,
                                    itemLabels: categoryLabels,
                                    onChanged: (value) {
                                      final index = categories.indexWhere(
                                        (e) => e.id.toString() == value,
                                      );
                                      if (index != -1) {
                                        provider
                                            .getSellerSubCategoryList(index);
                                      }
                                    },
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // Subcategory
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _fieldLabel(
                                    getTranslated('subcategory', context) ??
                                        'Subcategory',
                                  ),
                                  _styledDropdown<String>(
                                    value: provider.selectedSellerSubCateId
                                        ?.toString(),
                                    hint: getTranslated('select', context) ??
                                        'Select',
                                    items: subItems,
                                    itemLabels: subLabels,
                                    onChanged: (value) {
                                      final index = subCategories.indexWhere(
                                        (e) => e.id.toString() == value,
                                      );
                                      if (index != -1) {
                                        provider.selectSellerSubCategory(index);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      _socialMediaSection(),
                      const SizedBox(height: 20),
                      _availabilitySection(context, weekDates),
                      const SizedBox(height: 20),
                      _sectionLabel(
                        '${getTranslated('upload_work', context) ?? 'Upload Work'} (Images)',
                      ),
                      const SizedBox(height: 12),
                      _uploadWorkRow(),
                      const SizedBox(height: 20),
                      _sectionLabel(
                        '${getTranslated('certificate', context) ?? 'Certificate'} (PDF / JPG)',
                      ),
                      const SizedBox(height: 12),
                      _certificateUploadBox(),
                      if (existingCertificates.isNotEmpty ||
                          pdfFiles.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ..._certificatePreviewList(),
                      ],
                    ],
                  ),
                ),
              ),
              _bottomSubmitButton(profile),
            ],
          );
        },
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF4A4A4A),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF1A1A1A),
      ),
    );
  }

  Widget _profilePhotoPicker(ProfileProvider profile) {
    final splash = Provider.of<SplashProvider>(context, listen: false);
    final imageName = profile.userInfoModel?.image ?? '';
    final imageUrl = imageName.isEmpty
        ? ''
        : '${splash.baseUrls?.sellerImageUrl ?? ''}/$imageName';

    Widget avatar;
    if (file != null) {
      avatar = Image.file(file!, fit: BoxFit.cover);
    } else if (imageUrl.isNotEmpty) {
      avatar = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: const Color(0xFFF0F0F0),
          child: const Icon(Icons.person, size: 44, color: Color(0xFFBDBDBD)),
        ),
      );
    } else {
      avatar = Container(
        color: const Color(0xFFF0F0F0),
        child: const Icon(Icons.person, size: 44, color: Color(0xFFBDBDBD)),
      );
    }

    return GestureDetector(
      onTap: _showSelectionDialog,
      child: Stack(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _purple.withOpacity(0.25), width: 2),
            ),
            padding: const EdgeInsets.all(3),
            child: ClipOval(
              child: SizedBox(width: 88, height: 88, child: avatar),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: _purple,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 15,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultilineField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E8)),
          ),
          child: TextField(
            controller: controller,
            maxLines: 4,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(color: Color(0xFFBDBDBD), fontSize: 15),
              border: InputBorder.none,
              counterText: '',
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  String? _normalizeGender(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final lower = value.trim().toLowerCase();
    if (_genderOptions.contains(lower)) return lower;
    return null;
  }

  Widget _styledDropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    Map<T, String>? itemLabels,
    required ValueChanged<T?> onChanged,
  }) {
    final uniqueItems = <T>[];
    final seen = <T>{};
    for (final item in items) {
      if (seen.add(item)) uniqueItems.add(item);
    }
    T? safeValue;
    if (value != null && uniqueItems.contains(value)) {
      safeValue = value;
    }

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: safeValue,
          hint: Text(
            hint,
            style: const TextStyle(color: Color(0xFFBDBDBD), fontSize: 15),
          ),
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF9E9E9E)),
          items: uniqueItems
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    itemLabels?[item] ?? item.toString(),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _socialMediaSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                getTranslated('social_media', context) ?? 'Social Media',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '(${getTranslated('optional', context) ?? 'Optional'})',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _socialField(
            icon: Icons.play_circle_outline,
            iconColor: const Color(0xFFFF0000),
            controller: youtubeController,
            hint: 'https://www.youtube.com/',
          ),
          const SizedBox(height: 12),
          _socialField(
            icon: Icons.language,
            iconColor: const Color(0xFF455A64),
            controller: websiteController,
            hint: 'https://www.example.com/',
          ),
          const SizedBox(height: 12),
          _socialField(
            icon: Icons.camera_alt_outlined,
            iconColor: const Color(0xFFE1306C),
            controller: instagramController,
            hint: 'https://www.instagram.com/',
          ),
          const SizedBox(height: 12),
          _socialField(
            icon: Icons.facebook,
            iconColor: const Color(0xFF1877F2),
            controller: facebookController,
            hint: 'https://www.facebook.com/',
          ),
        ],
      ),
    );
  }

  Widget _socialField({
    required IconData icon,
    required Color iconColor,
    required TextEditingController controller,
    String hint = 'URL',
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle:
                    const TextStyle(color: Color(0xFFBDBDBD), fontSize: 15),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _availabilitySection(BuildContext context, List<DateTime> weekDates) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    getTranslated('availability', context) ?? 'Availability',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF4A4A4A),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '(${getTranslated('optional', context) ?? 'Optional'})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: _addFullTimeSlot,
                    child: Text(
                      getTranslated('full_time', context) ?? 'Full Time',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _orange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: weekDates.length,
              itemBuilder: (context, index) {
                final date = weekDates[index];
                final key = DateFormat('yyyy-MM-dd').format(date);
                final isSelected = selectedDateKeys.contains(key);
                final hasSlot = _hasSlotForDate(key);
                final locale = Localizations.localeOf(context).toLanguageTag();

                return GestureDetector(
                  onTap: () => _toggleDaySelection(date),
                  child: Container(
                    width: 52,
                    margin: const EdgeInsets.only(right: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? _purple : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? _purple
                            : hasSlot
                                ? _orange
                                : const Color(0xFFE8E8E8),
                        width: hasSlot && !isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE', locale).format(date).toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF1A1A1A),
                          ),
                        ),
                        if (hasSlot) ...[
                          const SizedBox(height: 3),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : _orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _timePickerField(
                  placeholder: getTranslated('from', context) ?? 'From',
                  value: _formatSlotTime(
                    _slotFrom,
                    getTranslated('from', context) ?? 'From',
                  ),
                  isPlaceholder: _slotFrom == null,
                  onTap: _pickSlotFrom,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _timePickerField(
                  placeholder: getTranslated('to', context) ?? 'To',
                  value: _formatSlotTime(
                    _slotTo,
                    getTranslated('to', context) ?? 'To',
                  ),
                  isPlaceholder: _slotTo == null,
                  onTap: _pickSlotTo,
                ),
              ),
            ],
          ),
          if (dateTimeSlots.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                children: weekDates
                    .where((d) =>
                        _hasSlotForDate(DateFormat('yyyy-MM-dd').format(d)))
                    .map((date) {
                  final key = DateFormat('yyyy-MM-dd').format(date);
                  final slot = dateTimeSlots[key]!.first;
                  final locale =
                      Localizations.localeOf(context).toLanguageTag();
                  final dayLabel =
                      DateFormat('EEE', locale).format(date).toUpperCase();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _orange.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: _orange.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _purple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            dayLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _purple,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.access_time, size: 16, color: _orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            slot.isFullTime
                                ? (getTranslated('full_time', context) ??
                                    'Full Time')
                                : '${AppTimeHelper.format(slot.from)} - ${AppTimeHelper.format(slot.to)}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              dateTimeSlots.remove(key);
                              _syncSlotFieldsForSelectedDate();
                            });
                          },
                          child: const Icon(Icons.close,
                              size: 18, color: Color(0xFFE53935)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _timePickerField({
    required String placeholder,
    required String value,
    required bool isPlaceholder,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8E8)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isPlaceholder ? placeholder : value,
              style: TextStyle(
                fontSize: 15,
                color: isPlaceholder
                    ? const Color(0xFFBDBDBD)
                    : const Color(0xFF1A1A1A),
              ),
            ),
            const Icon(Icons.access_time, size: 20, color: Color(0xFF9E9E9E)),
          ],
        ),
      ),
    );
  }

  Widget _uploadWorkRow() {
    return SizedBox(
      height: 88,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          GestureDetector(
            onTap: pickMultipleImages,
            child: Container(
              width: 88,
              height: 88,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFD8D8D8),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.perm_media_outlined,
                      color: Color(0xFF9E9E9E), size: 22),
                  const SizedBox(height: 6),
                  Text(
                    (getTranslated('upload', context) ?? 'UPLOAD')
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF9E9E9E),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...List.generate(existingWorkImages.length, (index) {
            final path = existingWorkImages[index];
            final isVideo = _isVideoPath(path);
            return _workThumb(
              child: isVideo
                  ? WorkVideoThumb(networkUrl: path)
                  : CustomImage(
                      image: path,
                      fit: BoxFit.cover,
                    ),
              onRemove: () {
                setState(() => existingWorkImages.removeAt(index));
              },
            );
          }),
          ...List.generate(imageFiles.length, (index) {
            final fileItem = imageFiles[index];
            final isVideo = _isVideoPath(fileItem.path);
            return _workThumb(
              child: isVideo
                  ? WorkVideoThumb(filePath: fileItem.path)
                  : Image.file(fileItem, fit: BoxFit.cover),
              onRemove: () {
                setState(() => imageFiles.removeAt(index));
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _workThumb({required Widget child, required VoidCallback onRemove}) {
    return Stack(
      children: [
        Container(
          width: 88,
          height: 88,
          margin: const EdgeInsets.only(right: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: child,
          ),
        ),
        Positioned(
          top: 4,
          right: 14,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Color(0xFFE53935),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 12, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _certificateUploadBox() {
    return GestureDetector(
      onTap: pickPdf,
      child: DottedBorder(
        color: _orange,
        strokeWidth: 1.5,
        dashPattern: const [8, 5],
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        child: Container(
          width: double.infinity,
          height: 56,
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt_outlined, color: _orange, size: 22),
              const SizedBox(width: 8),
              Text(
                getTranslated('upload_certificate', context) ??
                    'Upload Certificate (PDF / JPG)',
                style: const TextStyle(
                  color: _orange,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _certificatePreviewList() {
    final widgets = <Widget>[];
    for (final fileUrl in existingCertificates) {
      widgets.add(_certificatePreviewItem(
        name: fileUrl.split('/').last,
        networkUrl: fileUrl,
        onRemove: () => setState(() => existingCertificates.remove(fileUrl)),
      ));
    }
    for (final file in pdfFiles) {
      widgets.add(_certificatePreviewItem(
        name: file.path.split('/').last,
        localPath: file.path,
        onRemove: () => setState(() => pdfFiles.remove(file)),
      ));
    }
    return widgets;
  }

  bool _isCertificateImage(String path) {
    final clean = path.toLowerCase().split('?').first;
    return ['jpg', 'jpeg', 'png', 'webp', 'gif']
        .any((ext) => clean.endsWith('.$ext'));
  }

  Widget _certificatePreviewItem({
    required String name,
    required VoidCallback onRemove,
    String? networkUrl,
    String? localPath,
  }) {
    final path = localPath ?? networkUrl ?? name;
    final isImage = _isCertificateImage(path);

    Widget leading;
    if (isImage && localPath != null) {
      leading = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(localPath),
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image,
            color: Color(0xFF9E9E9E),
          ),
        ),
      );
    } else if (isImage && networkUrl != null) {
      leading = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          networkUrl,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image,
            color: Color(0xFF9E9E9E),
          ),
        ),
      );
    } else {
      leading = Icon(
        isImage ? Icons.image : Icons.picture_as_pdf,
        color: isImage ? _purple : Colors.red,
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 18, color: Color(0xFF9E9E9E)),
          ),
        ],
      ),
    );
  }

  Widget _bottomSubmitButton(ProfileProvider profile) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: profile.isUpdatingProfile ? null : _updateUserAccount,
            style: ElevatedButton.styleFrom(
              backgroundColor: _purple,
              disabledBackgroundColor: _purple.withValues(alpha: 0.6),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: profile.isUpdatingProfile
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    getTranslated('update_portfolio', context) ?? 'Update',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// downloadInvoice(ProfileProvider profile) {
//   return Card(
//     elevation: 0,
//     child: InkWell(
//         child: ListTile(
//           dense: true,
//           trailing: Icon(
//             Icons.keyboard_arrow_right,
//             color: Theme.of(context).primaryColor,
//           ),
//           leading: Icon(
//             Icons.receipt,
//             color: Theme.of(context).primaryColor,
//           ),
//           title: Text(
//             "Download Certificate",
//             style: Theme.of(context)
//                 .textTheme
//                 .titleSmall!
//                 .copyWith(color: Theme.of(context).colorScheme.surfaceTint),
//           ),
//         ),
//         onTap: () async {
//           Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) =>
//                     HtmlToPdfConverter(profile.userInfoModel!.certificate!),
//               ));
//           // _launchUrl(Uri.parse(profile.userInfoModel!.certificate!));
//
//           // try {
//           //   DateTime date = DateFormat('yyyy-MM-dd')
//           //       .parse(profile.userInfoModel!.plan_expire_date!);
//           //   if (date.isBefore(DateTime.now())) {
//           //     showCustomSnackBar("Please purchase plan", Get.context!);
//           //   } else {
//           //     _launchUrl(Uri.parse(profile.userInfoModel!.certificate!));
//           //   }
//           // } catch (e) {
//           //   showCustomSnackBar("Please purchase plan", Get.context!);
//           //   print(e);
//           // }
//
// //             final plugin = DeviceInfoPlugin();
// //             final android = await plugin.androidInfo;
// //             print("++++++++++++");
// //             var status = android.version.sdkInt! < 33
// //                 ? await Permission.storage.request()
// //                 : PermissionStatus.granted;
// //
// //             // status = await Permission.storage.request();
// //             //await Permission.storage.request();
// //             print("++++++++++++${status}");
// //             if (status == PermissionStatus.granted) {
// //               if (mounted) {
// //                 setState(() {
// //                   _isProgress = true;
// //                 });
// //               }
// //               var targetPath;
// //
// //               if (Platform.isIOS) {
// //                 var target = await getApplicationDocumentsDirectory();
// //                 targetPath = target.path.toString();
// //               } else {
// //                 var downloadsDirectory =
// //                     await getApplicationDocumentsDirectory();
// //                 // = await DownloadsPathProvider.downloadsDirectory;
// //                 targetPath = downloadsDirectory!.path.toString();
// //               }
// //
// //               var targetFileName = "Invoice_${"widget.model!.id"}";
// //               var generatedPdfFile, filePath;
// //
// //               try {
// //                 generatedPdfFile =
// //                     await FlutterHtmlToPdf.convertFromHtmlContent("""
// // <!DOCTYPE html>
// // <html>
// // <head>
// //   <style>
// //   table, th, td {
// //     border: 1px solid black;
// //     border-collapse: collapse;
// //   }
// //   th, td, p {
// //     padding: 5px;
// //     text-align: left;
// //   }
// //   </style>
// // </head>
// //   <body>
// //     <h2>PDF Generated with flutter_html_to_pdf plugin</h2>
// //     <table style="width:100%">
// //       <caption>Sample HTML Table</caption>
// //       <tr>
// //         <th>Month</th>
// //         <th>Savings</th>
// //       </tr>
// //       <tr>
// //         <td>January</td>
// //         <td>100</td>
// //       </tr>
// //       <tr>
// //         <td>February</td>
// //         <td>50</td>
// //       </tr>
// //     </table>
// //     <p>Image loaded from web</p>
// //     <img src="https://i.imgur.com/wxaJsXF.png" alt="web-img">
// //   </body>
// // </html>
// // """, targetPath, targetFileName);
// //                 filePath = generatedPdfFile.path;
// //               } on Exception {
// //                 //  filePath = targetPath + "/" + targetFileName + ".html";
// //                 generatedPdfFile =
// //                     await FlutterHtmlToPdf.convertFromHtmlContent("""
// // <!DOCTYPE html>
// // <html>
// // <head>
// //   <style>
// //   table, th, td {
// //     border: 1px solid black;
// //     border-collapse: collapse;
// //   }
// //   th, td, p {
// //     padding: 5px;
// //     text-align: left;
// //   }
// //   </style>
// // </head>
// //   <body>
// //     <h2>PDF Generated with flutter_html_to_pdf plugin</h2>
// //     <table style="width:100%">
// //       <caption>Sample HTML Table</caption>
// //       <tr>
// //         <th>Month</th>
// //         <th>Savings</th>
// //       </tr>
// //       <tr>
// //         <td>January</td>
// //         <td>100</td>
// //       </tr>
// //       <tr>
// //         <td>February</td>
// //         <td>50</td>
// //       </tr>
// //     </table>
// //     <p>Image loaded from web</p>
// //     <img src="https://i.imgur.com/wxaJsXF.png" alt="web-img">
// //   </body>
// // </html>
// // """, targetPath, targetFileName);
// //                 filePath = generatedPdfFile.path;
// //               }
// //
// //               if (mounted) {
// //                 setState(() {
// //                   _isProgress = false;
// //                 });
// //               }
// //               ScaffoldMessenger.of(context).showSnackBar(SnackBar(
// //                 content: Text(
// //                   "Invoice Path $targetFileName",
// //                   textAlign: TextAlign.center,
// //                   style:
// //                       TextStyle(color: Theme.of(context).colorScheme.onError),
// //                 ),
// //                 action: SnackBarAction(
// //                     label: "View",
// //                     textColor: Theme.of(context).colorScheme.primary,
// //                     onPressed: () async {
// //                       final result = await OpenFilex.open(filePath);
// //                       print("object${result.message}");
// //                     }),
// //                 backgroundColor:
// //                     Theme.of(context).colorScheme.onSecondaryContainer,
// //                 elevation: 1.0,
// //               ));
// //             }
//         }),
//   );
// }
class TimeRange {
  final TimeOfDay from;
  final TimeOfDay to;
  final bool isFullTime;

  TimeRange({
    required this.from,
    required this.to,
    this.isFullTime = false,
  });
}
