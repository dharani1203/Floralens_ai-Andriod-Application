import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';
import '../../services/groq_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _loading = false;

  static const List<Map<String, String>> _faqs = [
    {'q': '🌿 Benefits of Tulasi?', 'text': 'What are the medicinal benefits of Tulasi (Holy Basil)?'},
    {'q': '💊 How to use Aloe Vera?', 'text': 'How do I use Aloe Vera medicinally and what is the safe dosage?'},
    {'q': '💪 Ashwagandha uses?', 'text': 'What is Ashwagandha good for and what is the recommended dose?'},
    {'q': '🍎 Treat tomato blight?', 'text': 'How do I treat tomato early blight disease?'},
    {'q': '🌳 Safe dose of Neem?', 'text': 'What is the safe consumption of Neem and what are the risks?'},
    {'q': '🍇 Grape black rot?', 'text': 'How do I identify and treat grape black rot disease?'},
    {'q': '🥔 Potato late blight?', 'text': 'What causes potato late blight and how do I prevent it?'},
    {'q': '🌵 Aloe Vera benefits?', 'text': 'What are the skin and health benefits of Aloe Vera?'},
  ];

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty || _loading) return;
    final userMsg = text.trim();
    _ctrl.clear();

    setState(() {
      _messages.add(_ChatMsg(role: 'user', content: userMsg));
      _loading = true;
    });

    _scrollToBottom();

    final history = _messages
        .map((m) => {'role': m.role, 'content': m.content})
        .toList();

    final reply = await GroqService.chat(history);

    if (mounted) {
      setState(() {
        _messages.add(_ChatMsg(role: 'assistant', content: reply));
        _loading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bg,
        iconTheme: const IconThemeData(color: AppTheme.neonCyan),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.neonCyan.withAlpha(51),
                    AppTheme.neonGreen.withAlpha(51),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Text('🤖', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FloraBot AI',
                  style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Text(
                  'Plant Expert Assistant',
                  style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded,
                  color: AppTheme.textSecondary, size: 20),
              onPressed: () => setState(() => _messages.clear()),
              tooltip: 'Clear chat',
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcomeScreen()
                : _buildChatList(),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 12),

          // Bot avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.neonCyan.withAlpha(38),
                  AppTheme.neonGreen.withAlpha(38),
                ],
              ),
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppTheme.neonCyan.withAlpha(77), width: 2),
              boxShadow: [
                BoxShadow(
                    color: AppTheme.neonCyan.withAlpha(51),
                    blurRadius: 20),
              ],
            ),
            child: const Center(
                child: Text('🤖', style: TextStyle(fontSize: 36))),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

          const SizedBox(height: 16),

          Text(
            'FloraBot AI',
            style: GoogleFonts.spaceGrotesk(
              color: AppTheme.neonCyan,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn(duration: 500.ms, delay: 100.ms),

          const SizedBox(height: 6),

          const Text(
            'Your personal plant expert.\nAsk me anything about medicinal plants,\ndisease treatment, and crop care!',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
          ).animate().fadeIn(duration: 600.ms, delay: 200.ms),

          const SizedBox(height: 32),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Frequently Asked',
              style: GoogleFonts.spaceGrotesk(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15),
            ),
          ).animate().fadeIn(duration: 600.ms, delay: 300.ms),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _faqs
                .asMap()
                .entries
                .map(
                  (e) => GestureDetector(
                    onTap: () => _sendMessage(e.value['text']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard2,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: AppTheme.neonCyan.withAlpha(46)),
                      ),
                      child: Text(
                        e.value['q']!,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 13),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(
                          duration: 400.ms,
                          delay: Duration(
                              milliseconds: 350 + e.key * 50))
                      .slideY(begin: 0.2),
                )
                .toList(),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _messages.length + (_loading ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (i == _messages.length) {
          return _buildTypingBubble();
        }
        return _buildBubble(_messages[i], i);
      },
    );
  }

  Widget _buildBubble(_ChatMsg msg, int index) {
    final isUser = msg.role == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.neonCyan.withAlpha(38),
                    AppTheme.neonGreen.withAlpha(38),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child:
                  const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              decoration: BoxDecoration(
                color: isUser
                    ? AppTheme.neonGreen.withAlpha(31)
                    : AppTheme.bgCard2,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: Border.all(
                  color: isUser
                      ? AppTheme.neonGreen.withAlpha(51)
                      : AppTheme.divider,
                ),
              ),
              child: Text(
                msg.content,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.neonGreen.withAlpha(38),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.neonGreen.withAlpha(77)),
              ),
              child: const Center(
                child: Icon(Icons.person_rounded,
                    color: AppTheme.neonGreen, size: 16),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.neonCyan.withAlpha(38),
                  AppTheme.neonGreen.withAlpha(38),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Center(
                child: Text('🤖', style: TextStyle(fontSize: 14))),
          ),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.bgCard2,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppTheme.neonCyan,
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat())
                    .scaleY(
                      duration: 600.ms,
                      delay: Duration(milliseconds: i * 150),
                      begin: 0.4,
                      end: 1.0,
                      curve: Curves.easeInOut,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgCard2,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: TextField(
                  controller: _ctrl,
                  style: const TextStyle(
                      color: AppTheme.textPrimary, fontSize: 14),
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Ask about plants...',
                    hintStyle: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    isDense: true,
                  ),
                  onSubmitted: (v) {
                    if (!_loading) _sendMessage(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _loading ? null : () => _sendMessage(_ctrl.text),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: _loading
                      ? AppTheme.textSecondary.withAlpha(51)
                      : AppTheme.neonCyan,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: _loading
                      ? []
                      : [
                          BoxShadow(
                            color: AppTheme.neonCyan.withAlpha(102),
                            blurRadius: 12,
                          ),
                        ],
                ),
                child: Icon(
                  _loading
                      ? Icons.hourglass_empty_rounded
                      : Icons.send_rounded,
                  color: _loading
                      ? AppTheme.textSecondary
                      : AppTheme.bg,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMsg {
  final String role;
  final String content;
  const _ChatMsg({required this.role, required this.content});
}
