import 'package:flutter_app/core/app_strings.dart';
import 'package:flutter_app/core/constants.dart';
import 'package:flutter_app/features/dialogue/choice_list.dart';
import 'package:flutter_app/features/dialogue/dialogue_line.dart';
import 'package:flutter_app/features/dialogue/voice_reply.dart';
import 'package:flutter_app/models/dialogue.dart';
import 'package:flutter_app/state/audio_service.dart';
import 'package:material_ui/material_ui.dart';

class DialogueBox extends StatelessWidget {
  const DialogueBox({
    super.key,
    required this.speaker,
    required this.node,
    required this.choices,
    required this.onChoose,
    this.lives = 0,
    this.awaitingRetry = false,
    this.onSubmitInput,
  });

  final String speaker;
  final DialogueNode node;
  final List<DialogueChoice> choices;
  final ValueChanged<DialogueChoice> onChoose;
  final int lives;
  final bool awaitingRetry;
  final ValueChanged<String>? onSubmitInput;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      elevation: 8,
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(speaker, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DialogueLine(node.text),
            if (node.freeInput) ...[
              if (awaitingRetry) ...[
                const SizedBox(height: 8),
                DialogueLine(node.retryText ?? AppStrings.instance.dialogueRetry),
              ],
              const SizedBox(height: 12),
              _LivesRow(lives: lives, maxLives: AppConstants.dialogueLives),
              const SizedBox(height: 8),
              _DialogueInputField(
                key: ValueKey(node.id),
                submitLabel: AppStrings.instance.dialogueSubmit,
                onSubmit: onSubmitInput,
              ),
            ] else
              ChoiceList(choices: choices, onChoose: onChoose),
          ],
        ),
      ),
    );
  }
}

class _LivesRow extends StatelessWidget {
  const _LivesRow({required this.lives, required this.maxLives});

  final int lives;
  final int maxLives;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < maxLives; i++)
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Icon(
              i < lives ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color: i < lives
                  ? const Color(0xFFE53935)
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
      ],
    );
  }
}

class _DialogueInputField extends StatefulWidget {
  const _DialogueInputField({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
  });

  final String submitLabel;
  final ValueChanged<String>? onSubmit;

  @override
  State<_DialogueInputField> createState() => _DialogueInputFieldState();
}

class _DialogueInputFieldState extends State<_DialogueInputField> {
  final _controller = TextEditingController();
  late final AppLifecycleListener _lifecycle;
  VoiceReply? _voice;
  TextEditingValue _draft = TextEditingValue.empty;
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _cancelVoice);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) _cancelVoice();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _voice?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _cancelVoice() {
    if (_voice == null) return;
    _voice!.cancel();
    _controller.value = _draft;
    setState(() => _voice = null);
  }

  Future<void> _toggleVoice() async {
    final current = _voice;
    if (current != null) {
      setState(() => _stopping = true);
      await current.stop();
      return;
    }

    FocusScope.of(context).unfocus();
    _draft = _controller.value;
    _controller.clear();
    final voice = VoiceReply(audio: AudioScope.of(context));
    setState(() {
      _voice = voice;
      _stopping = false;
    });
    final text = await voice.listen((words) => _controller.text = words);
    if (!mounted || _voice != voice) return;
    setState(() => _voice = null);
    if (ModalRoute.isCurrentOf(context) == false) {
      _controller.value = _draft;
      return;
    }
    if (text == null || text.isEmpty) {
      _controller.value = _draft;
      final strings = AppStrings.instance;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            text == null ? strings.voiceUnavailable : strings.voiceNoSpeech,
          ),
        ),
      );
      return;
    }
    _controller.text = text;
    _submit();
  }

  void _submit() {
    final onSubmit = widget.onSubmit;
    if (onSubmit == null || _voice != null) {
      return;
    }
    final text = _controller.text;
    onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.instance;
    final listening = _voice != null;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            readOnly: listening,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: listening ? strings.voiceListening : null,
              suffixIcon: IconButton(
                enableFeedback: false,
                tooltip: listening ? strings.voiceStop : strings.voiceStart,
                onPressed: listening && _stopping ? null : _toggleVoice,
                icon: Icon(
                  listening ? Icons.stop_circle : Icons.mic,
                  color: listening ? Theme.of(context).colorScheme.error : null,
                ),
              ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(enableFeedback: false),
          onPressed: listening ? null : context.withTapSound(_submit),
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}
