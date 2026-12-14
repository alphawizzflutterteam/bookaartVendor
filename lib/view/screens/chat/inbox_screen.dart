import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/localization/language_constrants.dart';
import 'package:sixvalley_vendor_app/provider/chat_provider.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';
import 'package:sixvalley_vendor_app/view/base/custom_loader.dart';
import 'package:sixvalley_vendor_app/view/base/no_data_screen.dart';
import 'package:sixvalley_vendor_app/view/base/paginated_list_view.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/widget/chat_card_widget.dart';
import 'package:sixvalley_vendor_app/view/screens/chat/widget/chat_header.dart';

class InboxScreen extends StatefulWidget {
  final bool isBackButtonExist;
  const InboxScreen({
    Key? key,
    this.isBackButtonExist = true,
  }) : super(key: key);

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final ScrollController _scrollController = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final chat = Provider.of<ChatProvider>(context, listen: false);
    chat.getConversations(context, 1);
    chat.getUnreadCount();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!mounted) return;
      // Silent refresh — do not clear list (prevents blank UI on 429).
      chat.getConversations(context, 1, silent: true);
      chat.getUnreadCount();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.getIconBg(context),
      appBar: CustomAppBar(
        title: getTranslated('inbox', context),
        isBackButtonExist: widget.isBackButtonExist,
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          final conversations = chatProvider.filteredConversations;

          return Column(
            children: [
              const ChatHeader(),
              chatProvider.conversationModel != null
                  ? conversations.isNotEmpty
                      ? Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await chatProvider.getConversations(context, 1,
                                  reload: true);
                              await chatProvider.getUnreadCount();
                            },
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeDefault,
                                ),
                                child: PaginatedListView(
                                  reverse: false,
                                  scrollController: _scrollController,
                                  onPaginate: (int? offset) => chatProvider
                                      .getConversations(context, offset!),
                                  totalSize:
                                      chatProvider.conversationModel!.totalSize,
                                  offset: int.tryParse(chatProvider
                                              .conversationModel!.offset ??
                                          '1') ??
                                      1,
                                  enabledPagination: true,
                                  itemView: ListView.builder(
                                    itemCount: conversations.length,
                                    padding: EdgeInsets.zero,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) {
                                      return ChatCardWidget(
                                        conversation: conversations[index],
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                      : Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await chatProvider.getConversations(context, 1,
                                  reload: true);
                              await chatProvider.getUnreadCount();
                            },
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 80),
                                NoDataScreen(),
                              ],
                            ),
                          ),
                        )
                  : Expanded(
                      child: CustomLoader(
                        height: MediaQuery.of(context).size.height - 500,
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}
