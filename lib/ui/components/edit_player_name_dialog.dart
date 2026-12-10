import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';

/// Modal dialog for editing the player name while safely owning its
/// [TextEditingController] and [FocusNode] across the route pop animation.
class EditPlayerNameDialog extends StatefulWidget {
  const EditPlayerNameDialog({
    super.key,
    required this.initialName,
    this.title = 'Player Name',
    this.hintText = 'Masukkan nama pemain',
  });

  final String initialName;
  final String title;
  final String hintText;

  static Future<String?> show(
    BuildContext context, {
    required String initialName,
    String title = 'Player Name',
    String hintText = 'Masukkan nama pemain',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => EditPlayerNameDialog(
        initialName: initialName,
        title: title,
        hintText: hintText,
      ),
    );
  }

  @override
  State<EditPlayerNameDialog> createState() => _EditPlayerNameDialogState();
}

class _EditPlayerNameDialogState extends State<EditPlayerNameDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _close([String? result]) {
    _focusNode.unfocus();
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontWeight: FontWeight.w700,
          color: AppColors.quizTextNavy,
        ),
      ),
      content: TextField(
        controller: _controller,
        focusNode: _focusNode,
        maxLength: 24,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => _close(value.trim()),
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _close(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => _close(_controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
