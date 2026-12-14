import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';

class RegistrationFormStyles {
  static const Color purple = Color(0xFF6236B8);
  static const Color labelColor = Color(0xFF1A1A1A);
  static const Color hintColor = Color(0xFFBDBDBD);
  static const Color borderColor = Color(0xFFE8E8E8);
  static const Color subtitleColor = Color(0xFF9E9E9E);

  static InputDecoration fieldDecoration({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: hintColor, fontSize: 15),
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      suffixIcon: suffixIcon,
      counterText: '',
    );
  }

  static BoxDecoration fieldBoxDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: borderColor),
  );
}

class RegistrationSectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const RegistrationSectionHeader({
    Key? key,
    required this.title,
    required this.subtitle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: RegistrationFormStyles.labelColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: RegistrationFormStyles.subtitleColor,
          ),
        ),
      ],
    );
  }
}

class RegistrationLabeledField extends StatelessWidget {
  final String label;
  final String? optionalSuffix;
  final Widget child;

  const RegistrationLabeledField({
    Key? key,
    required this.label,
    required this.child,
    this.optionalSuffix,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: RegistrationFormStyles.labelColor,
            ),
            children: [
              TextSpan(text: label),
              if (optionalSuffix != null)
                TextSpan(
                  text: ' $optionalSuffix',
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    color: RegistrationFormStyles.subtitleColor,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class RegistrationTextField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const RegistrationTextField({
    Key? key,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.inputFormatters,
    this.maxLength,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: RegistrationFormStyles.fieldBoxDecoration,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        decoration: RegistrationFormStyles.fieldDecoration(hint: hint).copyWith(
          counterText: maxLength != null ? '' : null,
        ),
      ),
    );
  }
}

class RegistrationPasswordField extends StatefulWidget {
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;

  const RegistrationPasswordField({
    Key? key,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
  }) : super(key: key);

  @override
  State<RegistrationPasswordField> createState() =>
      _RegistrationPasswordFieldState();
}

class _RegistrationPasswordFieldState extends State<RegistrationPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: RegistrationFormStyles.fieldBoxDecoration,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: _obscure,
        textInputAction: widget.textInputAction,
        decoration: RegistrationFormStyles.fieldDecoration(
          hint: widget.hint,
          suffixIcon: IconButton(
            onPressed: () => setState(() => _obscure = !_obscure),
            icon: Icon(
              _obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: RegistrationFormStyles.hintColor,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class RegistrationPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;

  const RegistrationPhoneField({
    Key? key,
    required this.controller,
    this.focusNode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: RegistrationFormStyles.fieldBoxDecoration,
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🇮🇳', style: TextStyle(fontSize: 18)),
                SizedBox(width: 6),
                Text(
                  '+91',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: RegistrationFormStyles.labelColor,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: RegistrationFormStyles.subtitleColor,
                ),
              ],
            ),
          ),
          Container(width: 1, height: 28, color: RegistrationFormStyles.borderColor),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              maxLength: 11,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                _PhoneNumberFormatter(),
              ],
              decoration: RegistrationFormStyles.fieldDecoration(
                hint: '00000 00000',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RegistrationDropdownField extends StatelessWidget {
  final String label;
  final String? value;
  final List<String> items;
  /// Optional display labels keyed by [items] values (e.g. id → name).
  final Map<String, String>? itemLabels;
  final String hint;
  final ValueChanged<String?> onChanged;

  const RegistrationDropdownField({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    this.itemLabels,
    required this.hint,
    required this.onChanged,
  }) : super(key: key);

  List<String> _uniqueItems(List<String> source) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in source) {
      if (item.isEmpty) continue;
      if (seen.add(item)) result.add(item);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final uniqueItems = _uniqueItems(items);
    final safeValue =
        value != null && uniqueItems.contains(value) ? value : null;

    return RegistrationLabeledField(
      label: label,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: RegistrationFormStyles.fieldBoxDecoration,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: safeValue,
            isExpanded: true,
            hint: Text(
              hint,
              style: const TextStyle(
                color: RegistrationFormStyles.hintColor,
                fontSize: 15,
              ),
            ),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: RegistrationFormStyles.subtitleColor,
            ),
            items: uniqueItems
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      itemLabels?[item] ?? item,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        color: RegistrationFormStyles.labelColor,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class RegistrationSearchableDropdownField extends StatefulWidget {
  final String label;
  final String? value;
  final List<String> items;
  /// Optional display labels keyed by [items] values (e.g. id → name).
  final Map<String, String>? itemLabels;
  final String hint;
  final String searchHint;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  const RegistrationSearchableDropdownField({
    Key? key,
    required this.label,
    required this.value,
    required this.items,
    this.itemLabels,
    required this.hint,
    this.searchHint = 'Search',
    required this.onChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<RegistrationSearchableDropdownField> createState() =>
      _RegistrationSearchableDropdownFieldState();
}

class _RegistrationSearchableDropdownFieldState
    extends State<RegistrationSearchableDropdownField> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _uniqueItems(List<String> source) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in source) {
      if (item.isEmpty) continue;
      if (seen.add(item)) result.add(item);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final uniqueItems = _uniqueItems(widget.items);
    final safeValue =
        widget.value != null && uniqueItems.contains(widget.value)
            ? widget.value
            : null;

    return RegistrationLabeledField(
      label: widget.label,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: RegistrationFormStyles.fieldBoxDecoration,
        child: DropdownButtonHideUnderline(
          child: DropdownButton2<String>(
            value: safeValue,
            isExpanded: true,
            hint: Text(
              widget.hint,
              style: const TextStyle(
                color: RegistrationFormStyles.hintColor,
                fontSize: 15,
              ),
            ),
            iconStyleData: const IconStyleData(
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: RegistrationFormStyles.subtitleColor,
              ),
            ),
            items: uniqueItems
                .map(
                  (item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      widget.itemLabels?[item] ?? item,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        color: RegistrationFormStyles.labelColor,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: widget.enabled ? widget.onChanged : null,
            dropdownStyleData: DropdownStyleData(
              maxHeight: 320,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              offset: const Offset(0, -4),
            ),
            menuItemStyleData: const MenuItemStyleData(
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: 14),
            ),
            dropdownSearchData: DropdownSearchData<String>(
              searchController: _searchController,
              searchInnerWidgetHeight: 52,
              searchInnerWidget: Container(
                height: 52,
                padding: const EdgeInsets.only(
                  top: 8,
                  bottom: 8,
                  left: 8,
                  right: 8,
                ),
                child: TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    hintText: widget.searchHint,
                    hintStyle: const TextStyle(
                      color: RegistrationFormStyles.hintColor,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 20,
                      color: RegistrationFormStyles.subtitleColor,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: RegistrationFormStyles.borderColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: RegistrationFormStyles.borderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: RegistrationFormStyles.purple,
                      ),
                    ),
                  ),
                ),
              ),
              searchMatchFn: (item, searchValue) {
                final label =
                    (widget.itemLabels?[item.value] ?? item.value ?? '')
                        .toLowerCase();
                return label.contains(searchValue.toLowerCase());
              },
            ),
            onMenuStateChange: (isOpen) {
              if (!isOpen) _searchController.clear();
            },
          ),
        ),
      ),
    );
  }
}

class RegistrationMultiSelectField extends StatelessWidget {
  final String label;
  final String hint;
  final List<String> items;
  final Map<String, String>? itemLabels;
  final List<String> selectedValues;
  final int maxSelection;
  final ValueChanged<String> onToggle;

  const RegistrationMultiSelectField({
    Key? key,
    required this.label,
    required this.hint,
    required this.items,
    this.itemLabels,
    required this.selectedValues,
    this.maxSelection = 3,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final selectedNames = selectedValues
        .map((id) => itemLabels?[id] ?? id)
        .where((name) => name.trim().isNotEmpty)
        .toList();

    return RegistrationLabeledField(
      label: label,
      optionalSuffix: '(max $maxSelection)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            decoration: RegistrationFormStyles.fieldBoxDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedNames.isEmpty
                            ? (hint.isNotEmpty
                                ? hint
                                : 'Select up to $maxSelection')
                            : '${selectedValues.length}/$maxSelection selected',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selectedNames.isEmpty
                              ? RegistrationFormStyles.hintColor
                              : RegistrationFormStyles.purple,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.checklist_rounded,
                      size: 20,
                      color: RegistrationFormStyles.subtitleColor,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  const Text(
                    'Select a category first',
                    style: TextStyle(
                      fontSize: 14,
                      color: RegistrationFormStyles.hintColor,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: items.map((id) {
                      final name = itemLabels?[id] ?? id;
                      final isSelected = selectedValues.contains(id);
                      return FilterChip(
                        label: Text(name),
                        selected: isSelected,
                        showCheckmark: true,
                        selectedColor: RegistrationFormStyles.purple
                            .withValues(alpha: 0.14),
                        checkmarkColor: RegistrationFormStyles.purple,
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? RegistrationFormStyles.purple
                              : RegistrationFormStyles.labelColor,
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? RegistrationFormStyles.purple
                              : RegistrationFormStyles.borderColor,
                        ),
                        onSelected: (_) => onToggle(id),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RegistrationUploadCard extends StatelessWidget {
  static const Color _uploadedOrange = Color(0xFFFF8A00);

  final String title;
  final File? imageFile;
  final VoidCallback onUpload;
  final VoidCallback? onRemove;

  const RegistrationUploadCard({
    Key? key,
    required this.title,
    required this.imageFile,
    required this.onUpload,
    this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasImage = imageFile != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RegistrationFormStyles.borderColor),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  title.toLowerCase().contains('logo') || title.contains('लोगो')
                      ? Icons.image_outlined
                      : Icons.badge_outlined,
                  color: const Color(0xFF9E9E9E),
                  size: 22,
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: RegistrationFormStyles.labelColor,
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: hasImage
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  imageFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Icon(
                                Icons.image_outlined,
                                color: Color(0xFF9E9E9E),
                                size: 22,
                              ),
                      ),
                    ),
                    if (hasImage && onRemove != null)
                      Positioned(
                        top: -6,
                        right: -6,
                        child: GestureDetector(
                          onTap: onRemove,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE53935),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasImage)
            Container(
              width: double.infinity,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0E8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: _uploadedOrange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    getTranslated('uploaded', context) ?? 'Uploaded',
                    style: const TextStyle(
                      color: _uploadedOrange,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onUpload,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RegistrationFormStyles.purple,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  getTranslated('upload', context) ?? 'Upload',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<ImageSource?> showRegistrationImageSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      getTranslated('upload_image_from', context) ??
                          'Upload Image From',
                      style: const TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetContext),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE53935),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ImageSourceTile(
                icon: Icons.camera_alt_outlined,
                label: getTranslated('camera', context) ?? 'Camera',
                onTap: () =>
                    Navigator.pop(sheetContext, ImageSource.camera),
              ),
              const SizedBox(height: 8),
              _ImageSourceTile(
                icon: Icons.photo_library_outlined,
                label: getTranslated('gallery', context) ?? 'Gallery',
                onTap: () =>
                    Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ImageSourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ImageSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: RegistrationFormStyles.labelColor),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: RegistrationFormStyles.labelColor,
        ),
      ),
    );
  }
}

class RegistrationPrimaryButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const RegistrationPrimaryButton({
    Key? key,
    required this.label,
    required this.isLoading,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: RegistrationFormStyles.purple,
          disabledBackgroundColor:
              RegistrationFormStyles.purple.withValues(alpha: 0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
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
    if (digits.length > 10) return oldValue;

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
