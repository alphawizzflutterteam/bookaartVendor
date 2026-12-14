import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/base/custom_snackbar.dart';

class SendMessageWidget extends StatefulWidget {
  final int userId;
  final VoidCallback? onMessageSent;

  const SendMessageWidget({
    Key? key,
    required this.userId,
    this.onMessageSent,
  }) : super(key: key);

  @override
  State<SendMessageWidget> createState() => _SendMessageWidgetState();
}

class _SendMessageWidgetState extends State<SendMessageWidget> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  static const int _maxFileBytes = 10 * 1024 * 1024;

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final response = await Provider.of<ChatProvider>(context, listen: false)
        .sendTextMessage(widget.userId, text, context);
    if (response.response?.statusCode == 200 && mounted) {
      _controller.clear();
      if (Provider.of<ChatProvider>(context, listen: false).isSendButtonActive) {
        Provider.of<ChatProvider>(context, listen: false)
            .toggleSendButtonActivity();
      }
      widget.onMessageSent?.call();
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null) return;

    final file = File(picked.path);
    if (!await _validateFile(file, isPdf: false)) return;

    final response = await Provider.of<ChatProvider>(context, listen: false).sendAttachment(
      userId: widget.userId,
      messageType: 'image',
      filePath: picked.path,
      context: context,
    );
    if (response.response?.statusCode == 200) {
      widget.onMessageSent?.call();
    }
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    if (!await _validateFile(file, isPdf: true)) return;

    final response = await Provider.of<ChatProvider>(context, listen: false).sendAttachment(
      userId: widget.userId,
      messageType: 'pdf',
      filePath: file.path,
      context: context,
    );
    if (response.response?.statusCode == 200) {
      widget.onMessageSent?.call();
    }
  }

  Future<bool> _validateFile(File file, {required bool isPdf}) async {
    final size = await file.length();
    if (size > _maxFileBytes) {
      if (mounted) {
        showCustomSnackBar(
          getTranslated('maximum_file_size_is', context) ?? 'Max file size 10MB',
          context,
        );
      }
      return false;
    }

    if (isPdf) return true;

    final ext = file.path.split('.').last.toLowerCase();
    const allowed = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
    if (!allowed.contains(ext) && mounted) {
      showCustomSnackBar(
        getTranslated('invalid_image_format', context) ??
            'Only jpeg, jpg, png, gif, webp allowed',
        context,
      );
      return false;
    }
    return true;
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(getTranslated('gallery', context) ?? 'Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(getTranslated('camera', context) ?? 'Camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('PDF'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPdf();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chat, _) {
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          color: Theme.of(context).cardColor,
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                IconButton(
                  onPressed: chat.isSending ? null : _showAttachmentOptions,
                  icon: Icon(
                    Icons.attach_file,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: titilliumRegular,
                    keyboardType: TextInputType.multiline,
                    maxLines: 4,
                    minLines: 1,
                    decoration: InputDecoration(
                      hintText: getTranslated('type_here', context),
                      hintStyle: titilliumRegular.copyWith(
                        color: ColorResources.hintTextColor,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      final active = value.trim().isNotEmpty;
                      if (active != chat.isSendButtonActive) {
                        chat.toggleSendButtonActivity();
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: chat.isSendButtonActive && !chat.isSending
                      ? _sendText
                      : null,
                  child: SizedBox(
                    width: Dimensions.iconSizeLarge,
                    height: Dimensions.iconSizeLarge,
                    child: Image.asset(
                      Images.send,
                      color: chat.isSendButtonActive && !chat.isSending
                          ? Theme.of(context).primaryColor
                          : ColorResources.hintTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
