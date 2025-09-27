// Enhanced Messages UI with animations, reactions, grouping, and more.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/intl.dart';
import 'package:lottoiq/adMobsGoogle/ad_cubit/ad_cubit.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/messages/bloc/messaging_bloc.dart';
import 'package:lottoiq/messages/bloc/messaging_event.dart';
import 'package:lottoiq/messages/bloc/messaging_state.dart';
import 'package:lottoiq/model/messaging_model.dart';
import 'package:lottoiq/notifications/local_notifications.dart';
import 'package:lottoiq/theme/myColor.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class Messages extends StatefulWidget {
  static const routeName = '/messages';
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  String senderName = "";
  bool _showScrollToBottom = false;

  @override
  void initState() {
    super.initState();
    context.read<MessageBloc>().add(LoadMessages());
    context.read<AuthBloc>().add(FetchUserDetailsRequested());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels <
          _scrollController.position.maxScrollExtent - 200) {
        setState(() => _showScrollToBottom = true);
      } else {
        setState(() => _showScrollToBottom = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  //how do I kee this ad and screen alive?
  @override
  bool get wantKeepAlive => true;
  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUserDetailsLoaded) {
          setState(() => senderName = state.name);
        }
      },
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: AppColors.pBlackOpacity,
            title: const Text(
              "Chat",
              style: TextStyle(
                color: AppColors.whiteText,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            iconTheme: const IconThemeData(color: AppColors.iconWhite),
          ),
          backgroundColor: AppColors.pBlackOpacity,
          body: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/home.jpeg',
                  fit: BoxFit.cover,
                ),
              ),

              GestureDetector(
                onTap: () => _focusNode.unfocus(),
                child: Column(
                  children: [
                    Expanded(
                      child: BlocBuilder<MessageBloc, MessageState>(
                        builder: (context, state) {
                          if (state is MessageLoading ||
                              state is MessageInitial) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.iconWhite,
                              ),
                            );
                          } else if (state is MessageLoaded) {
                            final messages = state.messages;
                            return ListView.builder(
                              controller: _scrollController,
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final message = messages[index];
                                final prev = index > 0
                                    ? messages[index - 1]
                                    : null;
                                final isCurrentUser =
                                    message.userId ==
                                    FirebaseAuth.instance.currentUser?.uid;

                                final time = message.timeStamp != null
                                    ? DateFormat(
                                        'hh:mm a',
                                      ).format(message.timeStamp)
                                    : 'Unknown';
                                final date = message.timeStamp != null
                                    ? DateFormat(
                                        'dd MMM yyyy',
                                      ).format(message.timeStamp)
                                    : 'Unknown';

                                final showDateHeader =
                                    prev == null ||
                                    !_isSameDay(
                                      prev.timeStamp ?? DateTime.now(),
                                      message.timeStamp ?? DateTime.now(),
                                    );

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (showDateHeader)
                                      Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Center(
                                          child: Text(
                                            date,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.whiteText,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Align(
                                      alignment: isCurrentUser
                                          ? Alignment.centerRight
                                          : Alignment.centerLeft,
                                      child: GestureDetector(
                                        onTap: () => _showMessageOptions(
                                          context,
                                          message,
                                        ),
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: AppColors.pBlackOpacity,
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.pBlackOpacity,
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                message.userName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                  color: AppColors.greenText,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Linkify(
                                                onOpen: (link) => launchUrl(
                                                  Uri.parse(link.url),
                                                ),
                                                text: message.message,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.whiteText,
                                                ),
                                                linkStyle: const TextStyle(
                                                  color: Colors.blueAccent,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.favorite,
                                                    size: 14,
                                                    color:
                                                        message.likedBy
                                                            .contains(
                                                              FirebaseAuth
                                                                  .instance
                                                                  .currentUser
                                                                  ?.uid,
                                                            )
                                                        ? Colors.red
                                                        : Colors.grey,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    '${message.likedBy.length}',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color:
                                                          AppColors.whiteText,
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    time,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: AppColors.greyText,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ).animate().fade(duration: 300.ms),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          } else {
                            return const Center(
                              child: Text(
                                "Error loading messages",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.normal,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    if (_showScrollToBottom)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: 12.0,
                            bottom: 8,
                          ),
                          child: FloatingActionButton.small(
                            onPressed: _scrollToBottom,
                            backgroundColor: AppColors.pGreenOpacity,
                            child: const Icon(
                              Icons.arrow_downward,
                              color: AppColors.whiteText,
                            ),
                          ),
                        ),
                      ),
                    BlocBuilder<AdCubit, List<BannerAd?>>(
                      builder: (context, banners) {
                        if (banners.isEmpty || banners[3] == null) {
                          return const SizedBox.shrink();
                        }

                        return SizedBox(
                          width: banners[3]!.size.width.toDouble(),
                          height: banners[3]!.size.height.toDouble(),
                          child: AdWidget(ad: banners[3]!),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              decoration: InputDecoration(
                                hintText: "Type a message...",
                                hintStyle: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  fontSize: 12,
                                  color: AppColors.greyText,
                                ),
                                fillColor: Colors.white,
                                filled: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(50),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          BlocBuilder<MessageBloc, MessageState>(
                            builder: (context, state) {
                              final isSending = state is MessageSending;
                              return GestureDetector(
                                onTap: isSending
                                    ? null
                                    : () async {
                                        final msg = _controller.text.trim();
                                        if (msg.isEmpty) return;
                                        final accessToken =
                                            await LocalNotificationService.generateFCMAccessToken();
                                        context.read<MessageBloc>().add(
                                          SendMessage(msg, senderName),
                                        );
                                        await LocalNotificationService.sendNotificationToLottiiqTopic(
                                          "Message From $senderName",
                                          msg,
                                          accessToken,
                                          'messages',
                                          "",
                                        );
                                        _controller.clear();
                                        HapticFeedback.lightImpact();
                                      },
                                child: CircleAvatar(
                                  backgroundColor: AppColors.pGreenOpacity,
                                  child: isSending
                                      ? const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.iconWhite,
                                        )
                                      : const Icon(
                                          Icons.send,
                                          color: AppColors.whiteText,
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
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

  void _showMessageOptions(BuildContext context, ChatMessage message) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isLiked = message.likedBy.contains(currentUserId);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.pBlackOpacity,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? Colors.red : Colors.white,
            ),
            title: Text(
              isLiked ? 'Unlike' : 'Like',
              style: const TextStyle(
                color: AppColors.whiteText,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
            onTap: () {
              context.read<MessageBloc>().add(ToggleLikeMessage(message.id));
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.copy, color: Colors.white),
            title: const Text(
              'Copy Message',
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
            onTap: () {
              Clipboard.setData(ClipboardData(text: message.message));
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.share, color: Colors.white),
            title: const Text(
              'Share',
              style: TextStyle(
                color: AppColors.whiteText,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
            onTap: () async {
              try {
                final params = ShareParams(
                  text: message.message,
                  title: 'Sent From LottiIQ',
                );
                await SharePlus.instance.share(params);
                Navigator.pop(context);
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to share message: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          if (message.userId == currentUserId)
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.white),
              title: const Text(
                'Delete Message',
                style: TextStyle(
                  color: AppColors.whiteText,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
              onTap: () {
                context.read<MessageBloc>().add(
                  DeleteMessage(message.id, message.userId),
                );
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}
