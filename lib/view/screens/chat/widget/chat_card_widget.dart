import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/data/model/response/vendor_chat_model.dart';
import 'package:sixvalley_vendor_app/helper/date_converter.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/chat_screen.dart';

class ChatCardWidget extends StatelessWidget {
  final VendorConversation conversation;

  const ChatCardWidget({Key? key, required this.conversation}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final baseUrl = Provider.of<SplashProvider>(context, listen: false)
            .baseUrls
            ?.customerImageUrl ??
        '';
    final userId = conversation.userId;
    final image = conversation.user?.image ?? conversation.customer?.image;
    final name = conversation.displayName;
    final hasUnread = (conversation.unreadCount ?? 0) > 0;
    final imageUrl = image == null || image.isEmpty
        ? ''
        : image.startsWith('http')
            ? image
            : '$baseUrl/$image';

    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: Dimensions.paddingSizeExtraSmall),
      child: InkWell(
        onTap: () {
          if (userId == null) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
                userId: userId,
                name: name,
                userImage: image,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: hasUnread
                ? Theme.of(context).primaryColor.withOpacity(0.04)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipOval(
                child: CachedNetworkImage(
                  errorWidget: (ctx, url, err) => Image.asset(
                    Images.placeholderImage,
                    height: Dimensions.chatImage,
                    width: Dimensions.chatImage,
                    fit: BoxFit.cover,
                  ),
                  placeholder: (ctx, url) =>
                      Image.asset(Images.placeholderImage),
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  height: Dimensions.chatImage,
                  width: Dimensions.chatImage,
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: titilliumSemiBold.copyWith(
                              color: ColorResources.titleColor(context),
                              fontWeight: hasUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (conversation.updatedAt != null ||
                            conversation.createdAt != null)
                          Text(
                            DateConverter.customTime(DateTime.parse(
                                conversation.updatedAt ??
                                    conversation.createdAt!)),
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.displayMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: titilliumRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: ColorResources.getTextColor(context)
                                  .withOpacity(.8),
                            ),
                          ),
                        ),
                        if (hasUnread)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${conversation.unreadCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
