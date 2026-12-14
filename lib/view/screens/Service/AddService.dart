import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sixvalley_vendor_app/data/model/response/seller_category_model.dart';
import 'package:sixvalley_vendor_app/helper/time_picker_helper.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/shop_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/ServiceCategoryModel.dart';

import '../../../data/model/response/manage_service_model.dart';
import '../../base/custom_image.dart';
import '../../base/custom_snackbar.dart';
import '../../base/textfeild/lable_textfeild.dart';
import '../auth/widgets/registration_form_widgets.dart';
import '../auth/widgets/service_card_widget.dart';

class AddServices extends StatefulWidget {
  const AddServices({Key? key, this.service}) : super(key: key);

  final ManageServiceModel? service;

  @override
  State<AddServices> createState() => _AddServicesState();
}

class _AddServicesState extends State<AddServices> {
  static const Color _purple = Color(0xFF6236B8);
  static const Color _uploadedOrange = Color(0xFFFF8A00);

  bool _removedServiceImage = false;
  bool _removedThumbnail = false;

  List<Map<String, dynamic>> timeSlots = [
    {
      'id': 1,
      'date': DateTime.now(),
      'fromTime': null,
      'toTime': null,
    },
  ];

  bool buttonLogin = false;
  String? selectedCategory;

  List<XFile>? imagePathList = [];

  XFile? thumnailImage;

  /// API may return HTML (e.g. `<p>...</p>`); show plain text in the field.
  String _plainTextFromHtml(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    return html_parser.parse(html).body?.text.trim() ?? '';
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    var provider = Provider.of<SellerProvider>(context, listen: false);
    provider.pickServiceImage(false, false, true);
    if (widget.service != null) {
      provider.serviceName.text = widget.service?.name ?? '';
      provider.serviceDescription.text =
          _plainTextFromHtml(widget.service?.details);
      provider.unitPriceC.text = '${widget.service?.unitPrice ?? ''}';
      provider.tax.text = '${widget.service?.tax ?? ''}';
      provider.discountC.text = '${widget.service?.discount ?? ''}';
      provider.serviceDiscountType =
          widget.service?.discountType?.toLowerCase();
      provider.texModel = widget.service?.taxModel?.toLowerCase();
      provider.serviceType = widget.service?.serviceType?.toLowerCase();

      timeSlots = [];
      widget.service?.timeSlots?.forEach(
        (element) {
          timeSlots.add({
            'id': element.id,
            'date': DateTime.tryParse(element.date ?? '') ?? DateTime.now(),
            'fromTime': AppTimeHelper.parse(element.fromTime),
            'toTime': AppTimeHelper.parse(element.toTime),
          });
        },
      );

      setState(() {});
    } else {
      // Starting a fresh "Add Service" form — make sure no stale data is
      // left over from a previous edit screen that was opened and backed
      // out of without submitting.
      provider.serviceName.clear();
      provider.serviceDescription.clear();
      provider.unitPriceC.clear();
      provider.tax.clear();
      provider.discountC.clear();
      provider.serviceDiscountType = null;
      provider.texModel = null;
      provider.serviceType = null;

      timeSlots = [
        {
          'id': 1,
          'date': DateTime.now(),
          'fromTime': null,
          'toTime': null,
        },
      ];
      selectedCategory = null;
      _removedServiceImage = false;
      _removedThumbnail = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.service != null;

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
          isEdit
              ? (getTranslated('update_service', context) ?? 'Update Service')
              : (getTranslated('add_services', context) ?? 'Add Services'),
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: secondSign(context),
        ),
      ),
    );
  }

  Widget _buildMultilineField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4A4A4A),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E8)),
          ),
          child: TextField(
            controller: controller,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xFFBDBDBD),
                fontSize: 15,
              ),
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCard({
    required String title,
    required Widget preview,
    required VoidCallback onUpload,
    required bool hasImage,
    VoidCallback? onRemove,
    VoidCallback? onPreview,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.image_outlined,
                  size: 20,
                  color: Color(0xFF9E9E9E),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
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
                      child: GestureDetector(
                        onTap: hasImage ? onPreview : null,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: preview,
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
                borderRadius: BorderRadius.circular(10),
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
                  backgroundColor: _purple,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  getTranslated('upload', context) ?? 'Upload',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickServiceUpload({
    required SellerProvider provider,
    required bool isServiceImage,
  }) async {
    final source = await showRegistrationImageSourceSheet(context);
    if (source == null || !mounted) return;

    await provider.pickServiceImage(
      isServiceImage,
      !isServiceImage,
      false,
      source: source,
    );
    if (!mounted) return;
    setState(() {
      if (isServiceImage) {
        _removedServiceImage = false;
      } else {
        _removedThumbnail = false;
      }
    });
  }

  Widget _smallPreview(Widget child) {
    return Container(
      color: const Color(0xFFF0F0F0),
      alignment: Alignment.center,
      child: child,
    );
  }

  Widget secondSign(BuildContext context) {
    return Consumer<SellerProvider>(builder: (authContext, provider, _) {
      final isEdit = widget.service != null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LabeledTextField(
            label: getTranslated('service_name', context) ?? 'Service Name',
            hint: getTranslated('enter_service_name', context) ??
                'Enter Service Name',
            controller: provider.serviceName,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 20),
          _buildMultilineField(
            label: getTranslated('description', context) ?? 'Description',
            hint: getTranslated('enter_description', context) ??
                'Enter Description',
            controller: provider.serviceDescription,
          ),
          const SizedBox(height: 20),
          LabeledTextField(
            label:
                '${getTranslated('price', context) ?? 'Price'} (${getTranslated('optional', context) ?? 'Optional'})',
            hint: getTranslated('enter_price', context) ?? 'Enter Price',
            controller: provider.unitPriceC,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 20),
          _buildUploadCard(
            title: getTranslated('service_image', context) ?? 'Service Image',
            preview: _buildServiceImagePreviewSmall(context, provider),
            hasImage: provider.serviceImage != null ||
                _existingServiceImageUrl(context) != null,
            onUpload: () => _pickServiceUpload(
              provider: provider,
              isServiceImage: true,
            ),
            onPreview: () => _openFullImage(
              filePath: provider.serviceImage?.path,
              networkUrl: _existingServiceImageUrl(context),
            ),
            onRemove: () {
              provider.pickServiceImage(true, false, true);
              setState(() => _removedServiceImage = true);
            },
          ),
          const SizedBox(height: 16),
          _buildUploadCard(
            title: getTranslated('service_thumbnail', context) ??
                'Service Thumbnail',
            preview: _buildThumbnailPreviewSmall(context, provider),
            hasImage: provider.serviceThumbnail != null ||
                _existingThumbnailUrl(context) != null,
            onUpload: () => _pickServiceUpload(
              provider: provider,
              isServiceImage: false,
            ),
            onPreview: () => _openFullImage(
              filePath: provider.serviceThumbnail?.path,
              networkUrl: _existingThumbnailUrl(context),
            ),
            onRemove: () {
              provider.pickServiceImage(false, true, true);
              setState(() => _removedThumbnail = true);
            },
          ),
          const SizedBox(height: 28),
          provider.isLoading
              ? const Center(child: CircularProgressIndicator(color: _purple))
              : SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _submitService(context, provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _purple,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      isEdit
                          ? (getTranslated('update_service', context) ??
                              'Update Service')
                          : (getTranslated('add_service', context) ??
                              'Add Service'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
        ],
      );
    });
  }

  void _resetFormState() {
    setState(() {
      timeSlots = [
        {
          'id': 1,
          'date': DateTime.now(),
          'fromTime': null,
          'toTime': null,
        },
      ];
      selectedCategory = null;
      _removedServiceImage = false;
      _removedThumbnail = false;
    });
  }

  Future<void> _submitService(BuildContext context, SellerProvider provider) async {
    if (provider.serviceName.text.trim().isEmpty) {
      showCustomSnackBar('service name is required', context);
    } else if (provider.serviceDescription.text.trim().isEmpty) {
      showCustomSnackBar('description name is required', context);
    }
    // else if (provider.unitPriceC.text.trim().isEmpty) {
    //   showCustomSnackBar('unit price is required', context);
    // }
    else if (provider.serviceImage == null &&
        _existingServiceImageUrl(context) == null &&
        widget.service == null) {
      showCustomSnackBar('add service image', context);
    } else if (provider.serviceThumbnail == null &&
        _existingThumbnailUrl(context) == null &&
        widget.service == null) {
      showCustomSnackBar('add service thumbnail', context);
    } else {
      final serviceModel = SellerServiceModel(
        name: provider.serviceName.text,
        description: provider.serviceDescription.text,
        discount: provider.discountC.text,
        discountType: provider.serviceDiscountType,
        fromTime: '',
        toTime: '',
        date: '',
        serviceType: provider.serviceType,
        tax: provider.tax.text,
        taxModel: provider.texModel,
        unitPrice: provider.unitPriceC.text,
        sellerCategoryId: Provider.of<ProfileProvider>(context, listen: false)
            .userInfoModel
            ?.sellerCategoryId
            .toString(),
        sellerSubCategoryId:
            Provider.of<ProfileProvider>(context, listen: false)
                .userInfoModel
                ?.sellerSubCategoryId
                .toString(),
        isFaster: 0,
        timeSlot: const [],
      );
      final response =
          await provider.addService(context, serviceModel, id: widget.service?.id);
      final statusCode = response.response?.statusCode ?? 0;
      if (mounted && statusCode >= 200 && statusCode < 300) {
        _resetFormState();
      }
    }
  }

  int _timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

  bool _isSameSlotDate(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _slotsOverlap(Map<String, dynamic> a, Map<String, dynamic> b) {
    if (!_isSameSlotDate(a['date'] as DateTime?, b['date'] as DateTime?)) {
      return false;
    }
    final aFrom = a['fromTime'] as TimeOfDay?;
    final aTo = a['toTime'] as TimeOfDay?;
    final bFrom = b['fromTime'] as TimeOfDay?;
    final bTo = b['toTime'] as TimeOfDay?;
    if (aFrom == null || aTo == null || bFrom == null || bTo == null) {
      return false;
    }
    final aStart = _timeToMinutes(aFrom);
    final aEnd = _timeToMinutes(aTo);
    final bStart = _timeToMinutes(bFrom);
    final bEnd = _timeToMinutes(bTo);
    return aStart < bEnd && bStart < aEnd;
  }

  String? _validateTimeSlots() {
    for (final slot in timeSlots) {
      final from = slot['fromTime'] as TimeOfDay?;
      final to = slot['toTime'] as TimeOfDay?;
      final date = slot['date'] as DateTime?;
      if (from == null || to == null || date == null) {
        return getTranslated('add_time_slot_properly', context) ??
            'Please add time slot properly';
      }
      if (_timeToMinutes(to) <= _timeToMinutes(from)) {
        return getTranslated('to_time_must_be_after_from', context) ??
            'End time must be after start time';
      }
    }

    for (var i = 0; i < timeSlots.length; i++) {
      for (var j = i + 1; j < timeSlots.length; j++) {
        if (_slotsOverlap(timeSlots[i], timeSlots[j])) {
          return getTranslated('duplicate_or_overlapping_time_slot', context) ??
              'Cannot add same or overlapping time slots on the same date';
        }
      }
    }
    return null;
  }

  Widget _buildTimeSlotSection() {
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
              Text(
                getTranslated('time_slot', context) ?? 'Time Slot',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4A4A4A),
                ),
              ),
              GestureDetector(
                onTap: addNewSlot,
                child: Text(
                  getTranslated('add_more', context) ?? 'Add More',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _purple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(timeSlots.length, (index) {
            final slot = timeSlots[index];
            final fromTime = slot['fromTime'] as TimeOfDay?;
            final toTime = slot['toTime'] as TimeOfDay?;
            final date = slot['date'] as DateTime?;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (index > 0) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Slot ${index + 1}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => removeSlot(slot['id']),
                        child: Text(
                          getTranslated('remove', context) ?? 'Remove',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE53935),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                _slotPickerField(
                  placeholder: getTranslated('date', context) ?? 'Date',
                  value: formatDate(date),
                  isPlaceholder: date == null,
                  isDate: true,
                  onTap: () => pickDate(index),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _slotPickerField(
                        placeholder: getTranslated('from', context) ?? 'From',
                        value: formatTime(fromTime),
                        isPlaceholder: fromTime == null,
                        isDate: false,
                        onTap: () => pickTime(index, 'fromTime'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _slotPickerField(
                        placeholder: getTranslated('to', context) ?? 'To',
                        value: formatTime(toTime),
                        isPlaceholder: toTime == null,
                        isDate: false,
                        onTap: () => pickTime(index, 'toTime'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _slotPickerField({
    required String placeholder,
    required String value,
    required VoidCallback onTap,
    required bool isDate,
    bool isPlaceholder = false,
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
            Icon(
              isDate ? Icons.calendar_today_outlined : Icons.access_time,
              size: 20,
              color: const Color(0xFF9E9E9E),
            ),
          ],
        ),
      ),
    );
  }

  String? _existingServiceImageUrl(BuildContext context) {
    if (_removedServiceImage || widget.service == null) return null;
    final candidates =
        ServiceCardWidget.imageUrlCandidates(context, widget.service!);
    return candidates.isEmpty ? null : candidates.first;
  }

  String? _existingThumbnailUrl(BuildContext context) {
    if (_removedThumbnail || widget.service == null) return null;
    final baseUrls =
        Provider.of<SplashProvider>(context, listen: false).baseUrls;
    final thumbnail = widget.service!.thumbnail?.trim();
    if (baseUrls == null || thumbnail == null || thumbnail.isEmpty) {
      return null;
    }
    if (thumbnail.startsWith('http')) return thumbnail;
    final thumbBase = baseUrls.productThumbnailUrl;
    final imageBase = baseUrls.productImageUrl;
    if (thumbBase != null && thumbBase.isNotEmpty) {
      return '$thumbBase/$thumbnail';
    }
    if (imageBase != null && imageBase.isNotEmpty) {
      return '$imageBase/$thumbnail';
    }
    return null;
  }

  void _openFullImage({String? filePath, String? networkUrl}) {
    final hasFile = filePath != null && filePath.isNotEmpty;
    final hasNetwork = networkUrl != null && networkUrl.isNotEmpty;
    if (!hasFile && !hasNetwork) return;

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: hasFile
                      ? Image.file(
                          File(filePath!),
                          fit: BoxFit.contain,
                        )
                      : Image.network(
                          networkUrl!,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white70,
                            size: 64,
                          ),
                        ),
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildServiceImagePreviewSmall(
      BuildContext context, SellerProvider provider) {
    if (provider.serviceImage != null) {
      return Image.file(
        File(provider.serviceImage!.path),
        fit: BoxFit.cover,
      );
    }

    final existingUrl = _existingServiceImageUrl(context);
    if (existingUrl != null) {
      return CustomImage(image: existingUrl, fit: BoxFit.cover);
    }

    return _smallPreview(
      const Icon(Icons.image_outlined, color: Color(0xFFBDBDBD), size: 22),
    );
  }

  Widget _buildThumbnailPreviewSmall(
      BuildContext context, SellerProvider provider) {
    if (provider.serviceThumbnail != null) {
      return Image.file(
        File(provider.serviceThumbnail!.path),
        fit: BoxFit.cover,
      );
    }

    final existingUrl = _existingThumbnailUrl(context);
    if (existingUrl != null) {
      return CustomImage(image: existingUrl, fit: BoxFit.cover);
    }

    return _smallPreview(
      const Icon(Icons.image_outlined, color: Color(0xFFBDBDBD), size: 22),
    );
  }

  Future<void> pickDate(int index) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: timeSlots[index]['date'] ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;

    final previous = timeSlots[index]['date'];
    setState(() => timeSlots[index]['date'] = picked);

    for (var i = 0; i < timeSlots.length; i++) {
      if (i == index) continue;
      if (_slotsOverlap(timeSlots[index], timeSlots[i])) {
        setState(() => timeSlots[index]['date'] = previous);
        showCustomSnackBar(
          getTranslated('duplicate_or_overlapping_time_slot', context) ??
              'Cannot add same or overlapping time slots on the same date',
          context,
        );
        return;
      }
    }
  }

  Future<void> pickTime(int index, String key) async {
    final picked = await AppTimeHelper.showPicker(
      context: context,
      initialTime: timeSlots[index][key] ?? TimeOfDay.now(),
    );
    if (picked == null) return;

    final previous = timeSlots[index][key];
    setState(() => timeSlots[index][key] = picked);

    final from = timeSlots[index]['fromTime'] as TimeOfDay?;
    final to = timeSlots[index]['toTime'] as TimeOfDay?;
    if (from != null &&
        to != null &&
        _timeToMinutes(to) <= _timeToMinutes(from)) {
      setState(() => timeSlots[index][key] = previous);
      showCustomSnackBar(
        getTranslated('to_time_must_be_after_from', context) ??
            'End time must be after start time',
        context,
      );
      return;
    }

    for (var i = 0; i < timeSlots.length; i++) {
      if (i == index) continue;
      if (_slotsOverlap(timeSlots[index], timeSlots[i])) {
        setState(() => timeSlots[index][key] = previous);
        showCustomSnackBar(
          getTranslated('duplicate_or_overlapping_time_slot', context) ??
              'Cannot add same or overlapping time slots on the same date',
          context,
        );
        return;
      }
    }
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return '--:--';
    return AppTimeHelper.format(time);
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Date';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  void addNewSlot() {
    setState(() {
      timeSlots.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'date': DateTime.now(),
        'fromTime': null,
        'toTime': null,
      });
    });
  }

  void removeSlot(int id) {
    setState(() {
      timeSlots.removeWhere((e) => e['id'] == id);
    });
  }

  List<ServiceCategoryModel>? serviceModelList;

  Future<List<ServiceCategoryModel>?> getServiceCategory() async {
    try {
      // Retrieve token from SharedPreferences
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var token = prefs.getString(AppConstants.token) ?? "";

      // Make GET request
      final response = await http.get(
        Uri.parse(
            '${AppConstants.baseUrl}/api/v3/seller/services/service-category'),
        headers: {'Authorization': 'Bearer $token'},
      );

      // Check for successful response
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body) as List; // Parse JSON
        return jsonData
            .map((item) => ServiceCategoryModel.fromJson(item))
            .toList();
      } else {
        print('Error: ${response.statusCode} - ${response.reasonPhrase}');
        return null;
      }
    } catch (e) {
      print('Exception occurred: $e');
      return null;
    }
  }
}
