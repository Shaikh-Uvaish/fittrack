import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen>
    with SingleTickerProviderStateMixin {
  static const String _apiKey = '';
//API will be added here.
  late final GenerativeModel _model;

  bool _isLoading = false;
  late AnimationController _dotsController;

  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, dynamic>> _messages = [
    {
      'isUser': false,
      'text':
          'Hi! I am FitAI. Ask me anything about workouts, hydration, or fitness routines.',
    },
  ];

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'isUser': true, 'text': message});
      _isLoading = true;
    });

    _messageController.clear();

    const maxAttempts = 3;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await _model.generateContent([
          Content.text('''
You are FitAI, a helpful fitness assistant inside a fitness tracking app.

Answer clearly and practically.
Keep responses concise unless the user asks for detail.
Focus on workouts, exercise, hydration, nutrition basics, recovery, and general fitness.

User question:
$message
'''),
        ]);

        final aiResponse =
            response.text ?? 'Sorry, I could not generate a response.';

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _messages.add({'isUser': false, 'text': aiResponse});
        });

        return;
      } catch (e) {
        debugPrint('FitAI attempt $attempt failed: $e');

        if (attempt < maxAttempts) {
          await Future.delayed(Duration(seconds: attempt));
        } else {
          if (!mounted) return;

          setState(() {
            _isLoading = false;
            _messages.add({
              'isUser': false,
              'text':
                  'I am having trouble connecting right now. Please try again.',
            });
          });
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _model = GenerativeModel(
      model: 'gemini-3.8-flash',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        maxOutputTokens: 500,
        temperature: 0.7,
      ),
    );
  }

  @override
  void dispose() {
    _dotsController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0BE),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.brown.shade800,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFFF9A86),
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
            SizedBox(width: 10),
            Text('FitAI', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                // FitAI thinking indicator
                if (_isLoading && index == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.72),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                          bottomLeft: Radius.circular(5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.brown.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: AnimatedBuilder(
                        animation: _dotsController,
                        builder: (context, child) {
                          final dots = (_dotsController.value * 4).floor() % 4;

                          return Text(
                            '.' * dots,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFF9A86),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }

                final message = _messages[index];
                final isUser = message['isUser'] as bool;

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      gradient: isUser
                          ? const LinearGradient(
                              colors: [Color(0xFFFF9A86), Color(0xFFFFB399)],
                            )
                          : null,
                      color: isUser
                          ? null
                          : Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isUser ? 20 : 5),
                        bottomRight: Radius.circular(isUser ? 5 : 20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      message['text'] as String,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        color: isUser ? Colors.white : Colors.brown.shade800,
                        fontWeight: isUser ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Ask FitAI...',
                      hintStyle: TextStyle(color: Colors.brown.shade400),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.8),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isLoading ? null : _sendMessage,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFFFF9A86), Color(0xFFFFB399)],
                      ),
                    ),
                    child: Icon(
                      _isLoading
                          ? Icons.hourglass_top_rounded
                          : Icons.send_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
