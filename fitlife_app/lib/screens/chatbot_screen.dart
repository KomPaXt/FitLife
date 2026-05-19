import '../services/api_service.dart';
import '../data/app_data.dart';
import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController controller = TextEditingController();

  final List<Map<String, dynamic>> messages = [];

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    ApiService.warmupChatbot();
    for (final item in AppData.chatbotHistory) {
      final isUser = item.startsWith('USER:');

      messages.add({
        'isUser': isUser,
        'text': item.replaceFirst(
          isUser ? 'USER:' : 'AI:',
          '',
        ),
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void useStarterPrompt(String prompt) {
    controller.text = prompt;
    sendMessage();
  }

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add({
        'isUser': true,
        'text': text,
      });

      isLoading = true;
    });

    controller.clear();

    AppData.chatbotHistory.add('USER:$text');
    await AppData.saveData();

    try {
      final reply = await ApiService.sendChatbotMessage(
        userId: AppData.userId,
        message: text,
      );

      if (!mounted) return;

      setState(() {
        messages.add({
          'isUser': false,
          'text': reply,
        });
      });

      AppData.chatbotHistory.add('AI:$reply');
      await AppData.saveData();
    } catch (e) {
      if (!mounted) return;

      const fallback =
          'FitLife AI is offline right now. Please check Symfony and Ollama, then try again.';

      setState(() {
        messages.add({
          'isUser': false,
          'text': fallback,
        });
      });

      AppData.chatbotHistory.add('AI:$fallback');
      await AppData.saveData();
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Widget messageBubble(bool isUser, String text) {
    return Align(
      alignment:
          isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF7C3AED)
              : Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.white : Colors.black,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('FitLife AI'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF8F5FF),
      ),
      body: Column(
        children: [
          if (messages.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _PromptChip(
                    text: 'How many calories do I have left?',
                    onTap: () => useStarterPrompt('How many calories do I have left today?'),
                  ),
                  _PromptChip(
                    text: 'Give me a workout tip',
                    onTap: () => useStarterPrompt('Give me a workout tip for today.'),
                  ),
                  _PromptChip(
                    text: 'Protein advice',
                    onTap: () => useStarterPrompt('How can I reach my protein goal today?'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 180),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                return messageBubble(
                  message['isUser'],
                  message['text'],
                );
              },
            ),
          ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: CircularProgressIndicator(),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 130),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'Ask FitLife Coach...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                GestureDetector(
                  onTap: isLoading ? null : sendMessage,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7C3AED),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send,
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

class _PromptChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _PromptChip({
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: Colors.white,
      side: const BorderSide(
        color: Color(0xFFE5D8FF),
      ),
      onPressed: onTap,
    );
  }
}
