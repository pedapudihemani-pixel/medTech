import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/requirement.dart';
import '../../services/med_tech_api_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';

class B2BChatScreen extends StatefulWidget {
  final AppState appState;
  final String? initialRecipientName;
  final String? contextTitle;
  final String? conversationId;
  final String? recipientId;

  const B2BChatScreen({
    super.key,
    required this.appState,
    this.initialRecipientName,
    this.contextTitle,
    this.conversationId,
    this.recipientId,
  });

  @override
  State<B2BChatScreen> createState() => _B2BChatScreenState();
}

class _B2BChatScreenState extends State<B2BChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  String? _activeConversationId;
  Timer? _pollingTimer;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _activeConversationId = widget.conversationId;
    _loadMessages();

    // Poll for new messages every 6 seconds while the screen is open
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && _activeConversationId != null && _activeConversationId!.isNotEmpty) {
        _syncMessagesSilently();
      }
    });
  }

  Future<void> _loadMessages() async {
    if (_activeConversationId != null && _activeConversationId!.isNotEmpty) {
      final msgs = await MedTechApiService.instance.fetchMessages(
        _activeConversationId!,
        currentUserId: widget.appState.currentUser?.id,
      );
      if (mounted) {
        widget.appState.messages
          ..clear()
          ..addAll(msgs ?? []);
        setState(() {});
        _scrollToBottom();
      }
      return;
    }

    final convs = await MedTechApiService.instance.fetchConversations();
    if (convs != null && convs.isNotEmpty) {
      if (widget.recipientId != null && widget.recipientId!.isNotEmpty) {
        for (final c in convs) {
          if (c['buyerId'] == widget.recipientId ||
              c['vendorId'] == widget.recipientId ||
              c['recipientId'] == widget.recipientId) {
            _activeConversationId = c['id']?.toString();
            break;
          }
        }
      }

      if (_activeConversationId != null && mounted) {
        final msgs = await MedTechApiService.instance.fetchMessages(
          _activeConversationId!,
          currentUserId: widget.appState.currentUser?.id,
        );
        if (msgs != null && mounted) {
          widget.appState.messages
            ..clear()
            ..addAll(msgs);
          setState(() {});
          _scrollToBottom();
        }
        return;
      }
    }

    // New conversation without existing history
    if (mounted) {
      widget.appState.messages.clear();
      setState(() {});
    }
  }

  Future<void> _syncMessagesSilently() async {
    if (_activeConversationId == null) return;
    final msgs = await MedTechApiService.instance.fetchMessages(
      _activeConversationId!,
      currentUserId: widget.appState.currentUser?.id,
    );
    if (msgs != null && mounted) {
      final currentCount = widget.appState.messages.length;
      if (msgs.length != currentCount) {
        widget.appState.messages
          ..clear()
          ..addAll(msgs);
        setState(() {});
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _msgController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? directText]) async {
    final text = (directText ?? _msgController.text).trim();
    if (text.isEmpty || _isSending) return;

    final user = widget.appState.currentUser;
    final isVendor = user?.isVendor ?? false;
    final targetRecipientId = widget.recipientId;

    final optimisticMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _activeConversationId,
      senderName: user?.companyName ?? user?.hospitalName ?? user?.name ?? 'Me',
      senderRole: user?.roleDisplay ?? (isVendor ? 'Authorized Vendor' : 'Hospital Buyer'),
      message: text,
      timestamp: DateTime.now(),
      isMe: true,
    );

    setState(() {
      _isSending = true;
      widget.appState.addMessage(optimisticMsg);
      if (directText == null) {
        _msgController.clear();
      }
    });

    _scrollToBottom();

    try {
      final sent = await MedTechApiService.instance.sendMessage(
        conversationId: _activeConversationId,
        recipientId: targetRecipientId,
        content: text,
      );

      if (sent != null) {
        if (_activeConversationId == null || _activeConversationId!.isEmpty) {
          _activeConversationId = sent.conversationId;
        }
      }
    } catch (_) {
      // Optimistic message is already retained in appState
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _showAttachmentModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFBF1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.attach_file_rounded, size: 20, color: Color(0xFF0F766E)),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Attach Media or Documents',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.midnightNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildAttachmentTile(
                  icon: Icons.image_rounded,
                  color: const Color(0xFF10B981),
                  title: 'Photos & Images',
                  subtitle: 'Select equipment photos or catalog screenshots',
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final picker = ImagePicker();
                      final image = await picker.pickImage(source: ImageSource.gallery);
                      if (image != null) {
                        _sendMessage('📷 Photo: ${image.name}');
                      }
                    } catch (_) {}
                  },
                ),
                _buildAttachmentTile(
                  icon: Icons.videocam_rounded,
                  color: const Color(0xFF8B5CF6),
                  title: 'Videos & Demonstration Clips',
                  subtitle: 'Share equipment operational demonstration video',
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final picker = ImagePicker();
                      final video = await picker.pickVideo(source: ImageSource.gallery);
                      if (video != null) {
                        _sendMessage('🎥 Video: ${video.name}');
                      }
                    } catch (_) {}
                  },
                ),
                _buildAttachmentTile(
                  icon: Icons.camera_alt_rounded,
                  color: const Color(0xFFD97706),
                  title: 'Camera',
                  subtitle: 'Capture instant photo of equipment or document',
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final picker = ImagePicker();
                      final photo = await picker.pickImage(source: ImageSource.camera);
                      if (photo != null) {
                        _sendMessage('📷 Photo: ${photo.name}');
                      }
                    } catch (_) {}
                  },
                ),
                _buildAttachmentTile(
                  icon: Icons.picture_as_pdf_rounded,
                  color: const Color(0xFF2563EB),
                  title: 'PDF & Tender Documents',
                  subtitle: 'Technical datasheets, CDSCO certificates, BoQ',
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf', 'doc', 'docx', 'xlsx', 'xls'],
                      );
                      if (result != null && result.files.isNotEmpty) {
                        _sendMessage('📄 Document: ${result.files.first.name}');
                      }
                    } catch (_) {}
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.midnightNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: AppTheme.mutedSlate,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppTheme.deepTeal),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVendor = widget.appState.currentUser?.isVendor ?? false;

    final isAdminChat = widget.recipientId == 'admin' ||
        widget.recipientId == 'admin_001' ||
        (widget.initialRecipientName?.toLowerCase().contains('admin') ?? false);

    final chatPartnerTitle = widget.initialRecipientName ??
        (isAdminChat
            ? 'MED TECH Admin Support'
            : (isVendor ? 'Hospital Procurement Team' : 'Verified Medical Supplier'));
    final chatPartnerRole = isAdminChat
        ? 'Official Helpdesk • Platform Operations'
        : (isVendor
            ? 'Institutional Buyer • Active Channel'
            : 'Certified OEM Supplier • Verified Healthcare');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_rounded, size: 20, color: AppTheme.deepTeal),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isAdminChat
                        ? [const Color(0xFF0F172A), const Color(0xFF0D9488)]
                        : (isVendor
                            ? [const Color(0xFF0F766E), const Color(0xFF0D9488)]
                            : [const Color(0xFF092C4C), const Color(0xFF0F766E)]),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  isAdminChat
                      ? Icons.support_agent_rounded
                      : (isVendor ? Icons.local_hospital_rounded : Icons.domain_verification_rounded),
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            chatPartnerTitle,
                            style: GoogleFonts.manrope(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded, size: 15, color: Color(0xFF0D9488)),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            chatPartnerRole,
                            style: GoogleFonts.manrope(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(widget.contextTitle != null ? 38 : 1),
            child: Column(
              children: [
                if (widget.contextTitle != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0FDFA),
                      border: Border(
                        top: BorderSide(color: Color(0xFFE2E8F0)),
                        bottom: BorderSide(color: Color(0xFFCCFBF1)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFCCFBF1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.feed_outlined, size: 13, color: Color(0xFF0F766E)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.contextTitle!,
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F766E),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF99F6E4)),
                          ),
                          child: Text(
                            'Active RFQ',
                            style: GoogleFonts.manrope(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F766E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
              ],
            ),
          ),
        ),
        body: Column(
          children: [
            // Regulatory & Security Audit Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              color: const Color(0xFFF1F5F9),
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 14, color: AppTheme.deepTeal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'End-to-End Encrypted B2B Channel • Regulatory Procurement Audit Trail Active',
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Messages Stream / List
            Expanded(
              child: ListenableBuilder(
                listenable: widget.appState,
                builder: (context, _) {
                  final messages = widget.appState.messages;

                  if (messages.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      return _buildMessageBubble(msg);
                    },
                  );
                },
              ),
            ),

            // Bottom Input Bar
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: const Color(0xFFCCFBF1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 32,
                color: Color(0xFF0D9488),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Direct B2B Procurement Channel',
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Communicate directly with the verified counterparty to finalize delivery schedules, verify batch certifications, and confirm institutional pricing.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF64748B)),
                  const SizedBox(width: 6),
                  Text(
                    'End-to-End Encrypted B2B Channel',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isMe = msg.isMe;

    final isAttachment = msg.message.startsWith('📷 Photo:') ||
        msg.message.startsWith('🎥 Video:') ||
        msg.message.startsWith('📄 Document:');

    IconData attachIcon = Icons.attach_file_rounded;
    if (msg.message.startsWith('📷 Photo:')) {
      attachIcon = Icons.image_rounded;
    } else if (msg.message.startsWith('🎥 Video:')) {
      attachIcon = Icons.videocam_rounded;
    } else if (msg.message.startsWith('📄 Document:')) {
      attachIcon = Icons.picture_as_pdf_rounded;
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          gradient: isMe
              ? const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isMe ? null : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          border: isMe ? null : Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: isMe
                  ? const Color(0xFF0D9488).withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe) ...[
              Text(
                msg.senderName,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F766E),
                ),
              ),
              const SizedBox(height: 3),
            ],
            if (isAttachment) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.18)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      attachIcon,
                      size: 20,
                      color: isMe ? Colors.white : const Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        msg.message,
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: isMe ? Colors.white : const Color(0xFF0F172A),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                msg.message,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: isMe ? Colors.white : const Color(0xFF1E293B),
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                  style: GoogleFonts.manrope(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: isMe ? Colors.white.withValues(alpha: 0.75) : const Color(0xFF94A3B8),
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all_rounded,
                    size: 13,
                    color: Color(0xFF99F6E4),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Attachment Button
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.attach_file_rounded, color: Color(0xFF0F766E), size: 20),
                onPressed: _showAttachmentModal,
                tooltip: 'Attach Image / Video / PDF Document',
              ),
            ),
            const SizedBox(width: 10),
            // Text Input Field
            Expanded(
              child: TextField(
                controller: _msgController,
                focusNode: _focusNode,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Type your message...',
                  hintStyle: GoogleFonts.manrope(
                    fontSize: 12.5,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: const BorderSide(color: Color(0xFF0D9488), width: 1.8),
                  ),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 10),
            // Send Button
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0D9488).withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: IconButton(
                icon: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                onPressed: () => _sendMessage(),
                tooltip: 'Send Message',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
