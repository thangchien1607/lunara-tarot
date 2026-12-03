import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/lunara/lunara_glass.dart';
import '../../lunara_data/lunara_api.dart';

@RoutePage()
class ChatAiScreen extends StatefulWidget {
  const ChatAiScreen({super.key, this.initialTopic});
  final String? initialTopic;

  @override
  State<ChatAiScreen> createState() => _ChatAiScreenState();
}

class _ChatAiScreenState extends State<ChatAiScreen> {
  late final _input = TextEditingController(text: widget.initialTopic ?? '');
  final _messages = <Map<String, String>>[];
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    final user = {'role': 'user', 'content': text};
    setState(() {
      _sending = true;
      _error = null;
      _messages.add(user);
      _input.clear();
    });
    try {
      final history = _messages.length <= 9
          ? _messages
          : _messages.sublist(_messages.length - 9);
      final reply = await context.read<LunaraApi>().chat(history);
      if (mounted) {
        setState(() => _messages.add({'role': 'assistant', 'content': reply}));
      }
    } on AiFailure catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _messages.removeLast();
          _input.text = text;
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackground(
      child: SafeArea(
        child: Column(
          children: [
            const LunaraAppBar(title: 'Trò chuyện', subtitle: 'Lunara AI'),
            Expanded(
              child: _messages.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Text(
                          'Bạn muốn hỏi gì về lá bài, đường tay hoặc chòm sao?',
                        ),
                      ),
                    )
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final message = _messages[_messages.length - index - 1];
                        final user = message['role'] == 'user';
                        return Align(
                          alignment: user
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: 8,
                              left: user ? 36 : 0,
                              right: user ? 0 : 36,
                            ),
                            child: LiquidGlassCard(
                              padding: const EdgeInsets.all(12),
                              goldAccent: !user,
                              child: SelectableText(message['content']!),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_sending)
              const LinearProgressIndicator(
                semanticsLabel: 'Lunara đang trả lời',
              ),
            if (_error != null)
              Padding(padding: const EdgeInsets.all(12), child: Text(_error!)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: !_sending,
                      maxLength: 1200,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Nhắn cho Lunara',
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Gửi tin nhắn',
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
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
