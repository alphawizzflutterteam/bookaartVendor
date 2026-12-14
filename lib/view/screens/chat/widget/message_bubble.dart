import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/vendor_chat_model.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:url_launcher/url_launcher.dart';

class MessageBubble extends StatelessWidget {
  final VendorChatMessage message;
  final String? userImage;

  static const Color _vendorBubble = Color(0xFF6236B8);
  static const Color _userBubble = Color(0xFFFFFFFF);

  const MessageBubble({
    Key? key,
    required this.message,
    this.userImage,
  }) : super(key: key);

  String get _mediaBaseUrl => AppConstants.baseUrl;

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sellerId =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel?.id;
    final isMe = message.isFromVendor(currentSellerId: sellerId);
    final customerBaseUrl = Provider.of<SplashProvider>(context, listen: false)
            .baseUrls
            ?.customerImageUrl ??
        '';

    final avatarImage = userImage?.isNotEmpty == true
        ? userImage
        : message.user?.image;
    final avatarUrl = isMe || avatarImage == null || avatarImage.isEmpty
        ? ''
        : avatarImage.startsWith('http')
            ? avatarImage
            : '$customerBaseUrl/$avatarImage';

    final attachmentUrl = message.attachmentUrl(_mediaBaseUrl);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
              isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe) ...[
              _Avatar(imageUrl: avatarUrl),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.72,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? _vendorBubble : _userBubble,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isMe ? 16 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 16),
                      ),
                      boxShadow: isMe
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: _buildContent(
                      context,
                      attachmentUrl,
                      isMe: isMe,
                    ),
                  ),
                  if (message.createdAt != null) ...[
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        DateConverter.customTime(
                            DateTime.parse(message.createdAt!)),
                        style: robotoRegular.copyWith(
                          fontSize: 11,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (isMe) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    String attachmentUrl, {
    required bool isMe,
  }) {
    final textColor = isMe ? Colors.white : const Color(0xFF1A1A1A);

    if (message.isImage && attachmentUrl.isNotEmpty) {
      return GestureDetector(
        onTap: () => _openUrl(attachmentUrl),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: attachmentUrl,
            width: 200,
            fit: BoxFit.cover,
            placeholder: (_, __) => const SizedBox(
              width: 200,
              height: 120,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            errorWidget: (_, __, ___) =>
                Icon(Icons.broken_image, color: textColor),
          ),
        ),
      );
    }

    if (message.isPdf && attachmentUrl.isNotEmpty) {
      return InkWell(
        onTap: () => _openUrl(attachmentUrl),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.picture_as_pdf,
              color: isMe ? Colors.white : _vendorBubble,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message.message?.isNotEmpty == true
                    ? message.message!
                    : 'PDF Document',
                style: robotoRegular.copyWith(
                  color: textColor,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Text(
      message.message ?? '',
      style: robotoRegular.copyWith(
        fontSize: 15,
        height: 1.35,
        color: textColor,
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String imageUrl;

  const _Avatar({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              height: 34,
              width: 34,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => _placeholder(),
              placeholder: (_, __) => _placeholder(),
            )
          : _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 34,
      width: 34,
      color: const Color(0xFFE8E8E8),
      child: Image.asset(
        Images.placeholderImage,
        fit: BoxFit.cover,
      ),
    );
  }
}
