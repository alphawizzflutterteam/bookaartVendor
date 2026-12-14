import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:map_location_picker/map_location_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/localization_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/widgets/registration_form_widgets.dart';
import 'package:sixvalley_vendor_app/view/screens/more/html_view_screen.dart';

import '../../../../provider/shop_provider.dart';

class InfoFieldVIew extends StatefulWidget {
  final bool isShopInfo;

  const InfoFieldVIew({Key? key, this.isShopInfo = false}) : super(key: key);

  @override
  State<InfoFieldVIew> createState() => _InfoFieldVIewState();
}

class _InfoFieldVIewState extends State<InfoFieldVIew> {
  String? lat;
  String? long;

  @override
  void initState() {
    super.initState();
    getUserCurrentLocation();
    if (widget.isShopInfo) {
      Provider.of<SellerProvider>(context, listen: false)
          .getSellerCategory(context, 'en');
    }
  }

  Future<void> _openAddressPicker(AuthProvider authProvider) async {
    final initialLat = double.tryParse(lat ?? '') ?? 22.719568;
    final initialLng = double.tryParse(long ?? '') ?? 75.857727;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (pickerContext) => MapLocationPicker(
          searchConfig: SearchConfig(
            apiKey: AppConstants.mapKey,
            searchHintText: 'Search address',
            hideOnSelect: true,
            hideWithKeyboard: false,
          ),
          config: MapLocationPickerConfig(
            apiKey: AppConstants.mapKey,
            hideBottomCardOnKeyboard: true,
            hideMoreOptions: false,
            initialPosition: LatLng(initialLat, initialLng),
            bottomCardBuilder: (
              cardContext,
              result,
              address,
              isLoading,
              onNext,
              searchBar,
            ) {
              final canSelect =
                  !isLoading && result != null && address.trim().isNotEmpty;
              return SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x29000000),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Select your location',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isLoading
                                ? 'Loading address...'
                                : (address.trim().isEmpty
                                    ? 'Search or move the pin to choose an address'
                                    : address),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: canSelect ? onNext : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    RegistrationFormStyles.purple,
                                disabledBackgroundColor:
                                    Colors.grey.shade300,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Select Address',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            onSuggestionSelected: (details) {
              if (details == null) return;
              _applyPlaceDetails(authProvider, details);
              if (pickerContext.mounted) {
                Navigator.of(pickerContext).pop();
              }
            },
            onNext: (result) {
              if (result == null) return;
              _applyGeocodingResult(authProvider, result);
              if (pickerContext.mounted) {
                Navigator.of(pickerContext).pop();
              }
            },
            onAddressSelected: (result) {
              _applyGeocodingResult(authProvider, result);
            },
          ),
        ),
      ),
    );
  }

  void _applyAddressComponents(
    AuthProvider authProvider,
    List<AddressComponent> components,
  ) {
    for (final component in components) {
      if (component.types.contains('administrative_area_level_1')) {
        authProvider.stateController.text = component.longName;
      } else if (component.types.contains('locality')) {
        authProvider.cityController.text = component.longName;
      } else if (component.types.contains('sublocality_level_1') ||
          component.types.contains('neighborhood') ||
          component.types.contains('sublocality')) {
        authProvider.areaController.text = component.longName;
      } else if (component.types.contains('postal_code')) {
        authProvider.zipCodeController.text = component.longName;
      }
    }
  }

  void _applyGeocodingResult(
    AuthProvider authProvider,
    GeocodingResult result,
  ) {
    final address = result.formattedAddress?.trim() ?? '';
    if (address.isEmpty) return;

    authProvider.shopAddressController.text = address;
    authProvider.latController.text = result.geometry.location.lat.toString();
    authProvider.longController.text = result.geometry.location.lng.toString();
    _applyAddressComponents(authProvider, result.addressComponents);

    if (mounted) setState(() {});
  }

  void _applyPlaceDetails(
    AuthProvider authProvider,
    PlacesDetailsResponse details,
  ) {
    final place = details.result;
    final address = place.formattedAddress?.trim() ?? '';
    if (address.isEmpty) return;

    authProvider.shopAddressController.text = address;
    final location = place.geometry?.location;
    if (location != null) {
      authProvider.latController.text = location.lat.toString();
      authProvider.longController.text = location.lng.toString();
    }
    _applyAddressComponents(authProvider, place.addressComponents);

    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, LocalizationProvider>(
      builder: (authContext, authProvider, localizationProvider, _) {
        if (widget.isShopInfo) {
          return _buildArtistDetailsForm(authProvider);
        }
        return _buildBasicDetailsForm(authProvider);
      },
    );
  }

  Widget _buildBasicDetailsForm(AuthProvider authProvider) {
    final optional = getTranslated('optional', context) ?? 'Optional';
    final fullName = getTranslated('full_name', context) ?? 'Full Name';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RegistrationLabeledField(
          label: fullName,
          child: RegistrationTextField(
            hint: fullName,
            controller: authProvider.firstNameController,
            focusNode: authProvider.firstNameNode,
            textInputAction: TextInputAction.next,
            maxLength: AppConstants.nameMaxLength,
            inputFormatters: [
              FilteringTextInputFormatter.allow(AppConstants.nameInputPattern),
              LengthLimitingTextInputFormatter(AppConstants.nameMaxLength),
            ],
          ),
        ),
        const SizedBox(height: 20),
        RegistrationDropdownField(
          label: getTranslated('gender', context) ?? 'Gender',
          value: authProvider.selectedGender,
          items: const ['male', 'female', 'other'],
          itemLabels: const {
            'male': 'Male',
            'female': 'Female',
            'other': 'Other',
          },
          hint: getTranslated('select_gender', context) ?? 'Select Gender',
          onChanged: (value) => authProvider.setSelectedGender(value),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('mobile_number', context) ?? 'Mobile Number',
          child: RegistrationPhoneField(
            controller: authProvider.phoneController,
            focusNode: authProvider.phoneNode,
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('email_address', context) ?? 'Email Address',
          child: RegistrationTextField(
            hint: getTranslated('enter_email_address', context) ??
                'Enter Email Address',
            controller: authProvider.emailController,
            focusNode: authProvider.emailNode,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('create_password', context) ?? 'Create Password',
          child: RegistrationPasswordField(
            hint: '••••••••',
            controller: authProvider.passwordController,
            focusNode: authProvider.passwordNode,
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label:
              getTranslated('confirm_password', context) ?? 'Confirm Password',
          child: RegistrationPasswordField(
            hint: '••••••••',
            controller: authProvider.confirmPasswordController,
            focusNode: authProvider.confirmPasswordNode,
            textInputAction: TextInputAction.done,
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label:
              '${getTranslated('referral_code', context) ?? 'Referral Code'}($optional)',
          child: RegistrationTextField(
            hint:
                '${getTranslated('referral_code', context) ?? 'Referral Code'}($optional)',
            controller: authProvider.referalCodeController,
            focusNode: authProvider.referalCodeNode,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
          ),
        ),
      ],
    );
  }

  Widget _buildArtistDetailsForm(AuthProvider authProvider) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RegistrationLabeledField(
          label: getTranslated('artist_name', context) ??
              'Artist Name / Company Name / Business Name',
          child: RegistrationTextField(
            hint: getTranslated('enter_name', context) ??
                'Enter Artist / Company / Business Name',
            controller: authProvider.shopNameController,
            focusNode: authProvider.shopNameNode,
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('gst_number', context) ?? 'GST Number',
          child: RegistrationTextField(
            hint: getTranslated('enter_gst_number', context) ??
                'Enter GST Number',
            controller: authProvider.gstController,
            focusNode: authProvider.gstNode,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.text,
            maxLength: AppConstants.gstMaxLength,
            inputFormatters: [
              FilteringTextInputFormatter.allow(AppConstants.gstInputPattern),
              LengthLimitingTextInputFormatter(AppConstants.gstMaxLength),
              TextInputFormatter.withFunction((oldValue, newValue) {
                return newValue.copyWith(text: newValue.text.toUpperCase());
              }),
            ],
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('aadhaar_number', context) ??
              'Aadhaar Number (Optional)',
          child: RegistrationTextField(
            hint: '------------',
            controller: authProvider.adharController,
            focusNode: authProvider.adharNode,
            keyboardType: TextInputType.number,
            maxLength: 12,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('artist_address', context) ?? 'Artist Address',
          child: RegistrationTextField(
            hint: getTranslated('enter_address', context) ?? 'Enter Address',
            controller: authProvider.shopAddressController,
            focusNode: authProvider.shopAddressNode,
            readOnly: true,
            onTap: () => _openAddressPicker(authProvider),
          ),
        ),
        const SizedBox(height: 20),
        RegistrationLabeledField(
          label: getTranslated('artist_area', context) ?? 'Artist Area',
          child: RegistrationTextField(
            hint: getTranslated('enter_area', context) ?? 'Enter Area',
            controller: authProvider.areaController,
            focusNode: authProvider.areaNode,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: RegistrationLabeledField(
                label: getTranslated('city', context) ?? 'City',
                child: RegistrationTextField(
                  hint: getTranslated('enter_city', context) ?? 'Enter City',
                  controller: authProvider.cityController,
                  focusNode: authProvider.cityNode,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RegistrationLabeledField(
                label: getTranslated('state', context) ?? 'State',
                child: RegistrationTextField(
                  hint: getTranslated('enter_state', context) ?? 'Enter State',
                  controller: authProvider.stateController,
                  focusNode: authProvider.stateNode,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Consumer<SellerProvider>(
          builder: (context, provider, child) {
            final categories = provider.sellerCategoryList ?? [];
            final subCategories = provider.sellerSubCategoryList ?? [];
            final categoryItems =
                categories.map((e) => e.id.toString()).toList();
            final categoryLabels = {
              for (final e in categories) e.id.toString(): (e.name ?? ''),
            };
            final subItems =
                subCategories.map((e) => e.id.toString()).toList();
            final subLabels = {
              for (final e in subCategories) e.id.toString(): (e.name ?? ''),
            };

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RegistrationSearchableDropdownField(
                  label: getTranslated('category', context) ?? 'Category',
                  value: provider.selectedSellerCateId?.toString(),
                  items: categoryItems,
                  itemLabels: categoryLabels,
                  hint: getTranslated('select', context) ?? 'Select',
                  searchHint:
                      getTranslated('search_category', context) ??
                          'Search Category',
                  onChanged: (value) {
                    final index = categories.indexWhere(
                      (element) => element.id.toString() == value,
                    );
                    if (index != -1) {
                      provider.getSellerSubCategoryList(index);
                    }
                  },
                ),
                const SizedBox(height: 20),
                RegistrationSearchableDropdownField(
                  label:
                      getTranslated('subcategory', context) ?? 'Subcategory',
                  value: provider.selectedSellerSubCateId?.toString(),
                  items: subItems,
                  itemLabels: subLabels,
                  hint: getTranslated('select', context) ?? 'Select',
                  searchHint:
                      getTranslated('search_subcategory', context) ??
                          'Search Subcategory',
                  enabled: subItems.isNotEmpty,
                  onChanged: (value) {
                    final index = subCategories.indexWhere(
                      (element) => element.id.toString() == value,
                    );
                    if (index != -1) {
                      provider.selectSellerSubCategory(index);
                    }
                  },
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        RegistrationUploadCard(
          title: getTranslated('business_artist_logo', context) ??
              'Business/Artist Logo',
          imageFile: authProvider.shopLogo != null
              ? File(authProvider.shopLogo!.path)
              : null,
          onUpload: () => _pickRegistrationImage(
            authProvider,
            shopLogo: true,
          ),
          onRemove: () => authProvider.pickImage(
            false,
            true,
            true,
            false,
            false,
          ),
        ),
        RegistrationUploadCard(
          title: getTranslated('aadhar_card_front', context) ??
              'Aadhar Card Front (Optional)',
          imageFile: authProvider.aadharCard != null
              ? File(authProvider.aadharCard!.path)
              : null,
          onUpload: () => _pickRegistrationImage(
            authProvider,
            isAadhar: true,
          ),
          onRemove: () => authProvider.pickImage(
            false,
            false,
            true,
            true,
            false,
          ),
        ),
        RegistrationUploadCard(
          title: getTranslated('aadhar_card_back', context) ??
              'Aadhar Card Back (Optional)',
          imageFile: authProvider.aadharBack != null
              ? File(authProvider.aadharBack!.path)
              : null,
          onUpload: () => _pickRegistrationImage(
            authProvider,
            isAadharBack: true,
          ),
          onRemove: () => authProvider.pickImage(
            false,
            false,
            true,
            false,
            false,
            isAadharBack: true,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<AuthProvider>(
              builder: (context, provider, child) => Checkbox(
                value: provider.isTermsAndCondition,
                activeColor: RegistrationFormStyles.purple,
                checkColor: Colors.white,
                onChanged: provider.updateTermsAndCondition,
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HtmlViewScreen(
                        title: getTranslated('terms_and_condition', context),
                        url: Provider.of<SplashProvider>(context, listen: false)
                            .configModel!
                            .termsConditions,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        color: RegistrationFormStyles.subtitleColor,
                      ),
                      children: [
                        TextSpan(
                          text: '${getTranslated('i_agree_to_your', context)} ',
                        ),
                        TextSpan(
                          text: getTranslated('terms_and_condition', context),
                          style: const TextStyle(
                            color: RegistrationFormStyles.purple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickRegistrationImage(
    AuthProvider authProvider, {
    bool shopLogo = false,
    bool isAadhar = false,
    bool isAadharBack = false,
  }) async {
    final source = await showRegistrationImageSourceSheet(context);
    if (source == null || !mounted) return;

    await authProvider.pickImage(
      false,
      shopLogo,
      false,
      isAadhar,
      false,
      isAadharBack: isAadharBack,
      source: source,
    );
  }

  Future<void> getUserCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location Not Available');
      }
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    lat = position.latitude.toString();
    long = position.longitude.toString();

    if (mounted) {
      setState(() {
        lat = position.latitude.toString();
        long = position.longitude.toString();
      });
    }
  }
}
