import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../requests/domain/service_request.dart';
import '../data/chat_repository.dart';

/// Chat about one booked request (Figma Common «محادثة»):
/// my messages in teal, the other person's in light teal, input at the bottom.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.request, required this.myUid});

  final ServiceRequest request;
  final String myUid;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  late final Stream<List<ChatMessage>> _messages = AppServices.chat.watch(widget.request.id);

  @override
  void initState() {
    super.initState();
    AppServices.chatSeen.markSeen(widget.myUid, widget.request.id);
  }

  @override
  void dispose() {
    // Leaving the chat also counts as "read up to now".
    AppServices.chatSeen.markSeen(widget.myUid, widget.request.id);
    _text.dispose();
    super.dispose();
  }

  /// Figma «+»: send a photo (e.g. of the problem or the finished work).
  Future<void> _sendPhoto() async {
    final bytes = await pickPhoto(context);
    if (bytes == null) return;
    AppServices.chat.send(widget.request.id, widget.myUid, _text.text.trim(), image: bytes);
    _text.clear();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    AppServices.chat.send(widget.request.id, widget.myUid, text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    final otherName = widget.myUid == r.customerId ? r.providerName : r.customerName;

    return Scaffold(
      appBar: AppBar(
        title: Text(otherName),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.screenPadding),
            child: Center(
              child: Text(
                '${AppStrings.requestNo}${r.shortId}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<ChatMessage>>(
                stream: _messages,
                builder: (context, snap) {
                  final list = snap.data ?? const <ChatMessage>[];
                  if (snap.hasData && list.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          AppStrings.chatEmpty,
                          style: AppTextStyles.secondary,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  // reverse: true starts at the bottom (newest), like chat apps.
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(AppSpacing.screenPadding),
                    itemCount: list.length,
                    itemBuilder: (context, i) =>
                        _Bubble(message: list[i], mine: list[i].senderId == widget.myUid),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  IconButton.outlined(
                    onPressed: _sendPhoto,
                    icon: const Icon(Icons.add),
                    tooltip: AppStrings.addPhoto,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 1000,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: AppStrings.writeMessage,
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: _send,
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                    // The send arrow points left in Arabic (reading direction).
                    icon: const Icon(Icons.send, color: AppColors.onPrimary),
                    tooltip: AppStrings.sendRequest,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine});

  final ChatMessage message;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final time = message.createdAt;
    return Align(
      // In RTL, "start" is the right side: my messages on the right (Figma).
      alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.image != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: PhotoThumb(bytes: message.image!, size: 180),
              ),
            if (message.text.isNotEmpty)
              Text(
                message.text,
                style: AppTextStyles.body.copyWith(
                  color: mine ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ),
            // A clock means: saved on the phone, not on the server yet.
            time == null
                ? Icon(
                    Icons.schedule,
                    size: 12,
                    color: mine ? AppColors.onPrimary : AppColors.textMuted,
                  )
                : Text(
                    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 11,
                      color: mine ? AppColors.onPrimary : AppColors.textMuted,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
