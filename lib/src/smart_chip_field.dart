import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A Gmail-style chip input field that converts text into chips.
/// 
/// This widget solves the common backspace handling issue found in other
/// chip input packages by using a dual-layer architecture instead of WidgetSpan.
/// 
/// Example:
/// ```dart
/// SmartChipField(
///   hintText: 'Add recipients',
///   validator: ChipValidators.email,
///   onChanged: (chips) => print(chips),
/// )
/// ```
class SmartChipField extends StatefulWidget {
  /// Initial chips to display
  final List<String> initialChips;

  /// Validator function that returns null if valid, error string if invalid
  final String? Function(String)? validator;

  /// Called whenever the chips list changes
  final void Function(List<String>)? onChanged;

  /// Characters that trigger chip creation (default: [',', ' '])
  final List<String> separators;

  /// Placeholder text when field is empty
  final String hintText;

  /// Custom chip builder for advanced styling
  /// Parameters: (chipText, onDeleteCallback)
  final Widget Function(String, VoidCallback)? chipBuilder;

  /// Border color when field is focused
  final Color? focusedBorderColor;

  /// Border color when field is unfocused
  final Color? unfocusedBorderColor;

  /// Chip background color
  final Color? chipColor;

  /// Highlighted chip background color
  final Color? highlightedChipColor;

  const SmartChipField({
    super.key,
    this.initialChips = const [],
    this.validator,
    this.onChanged,
    this.separators = const [',', ' '],
    this.hintText = 'Enter text...',
    this.chipBuilder,
    this.focusedBorderColor,
    this.unfocusedBorderColor,
    this.chipColor,
    this.highlightedChipColor,
  });

  @override
  State<SmartChipField> createState() => _SmartChipFieldState();
}

class _SmartChipFieldState extends State<SmartChipField> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final List<String> _chips = [];
  int? _highlightedChipIndex;

  @override
  void initState() {
    super.initState();
    _chips.addAll(widget.initialChips);
    _textController.addListener(_onTextChanged);
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _textController.text;

    // Reset highlight when user starts typing
    if (text.isNotEmpty && _highlightedChipIndex != null) {
      setState(() => _highlightedChipIndex = null);
    }

    // Check if user typed a separator
    for (var separator in widget.separators) {
      if (text.endsWith(separator)) {
        _tryCreateChip(text.substring(0, text.length - 1).trim());
        return;
      }
    }
  }

  void _tryCreateChip(String value) {
    if (value.isEmpty) return;

    // Check for duplicates
    if (_chips.contains(value)) {
      _showError('Already added: $value');
      _textController.clear();
      return;
    }

    // Validate
    final error = widget.validator?.call(value);
    if (error == null) {
      setState(() {
        _chips.add(value);
        _textController.clear();
        _highlightedChipIndex = null;
      });
      widget.onChanged?.call(_chips);
    } else {
      _showError('$value: $error');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  void _removeChip(int index) {
    setState(() {
      _chips.removeAt(index);
      _highlightedChipIndex = null;
    });
    widget.onChanged?.call(_chips);
  }

  void _handleBackspace() {
    if (_textController.text.isEmpty && _chips.isNotEmpty) {
      if (_highlightedChipIndex != null) {
        // Second press: delete the highlighted chip
        _removeChip(_highlightedChipIndex!);
      } else {
        // First press: highlight the last chip
        setState(() {
          _highlightedChipIndex = _chips.length - 1;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final focusedColor = widget.focusedBorderColor ?? theme.colorScheme.primary;
    final unfocusedColor = widget.unfocusedBorderColor ?? Colors.grey.shade400;
    final chipColor = widget.chipColor ?? theme.colorScheme.primaryContainer;
    final highlightColor = widget.highlightedChipColor ?? 
        theme.colorScheme.primary.withOpacity(0.3);

    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: _focusNode.hasFocus ? focusedColor : unfocusedColor,
            width: _focusNode.hasFocus ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Render existing chips
            ..._chips.asMap().entries.map((entry) {
              final index = entry.key;
              final chip = entry.value;
              final isHighlighted = index == _highlightedChipIndex;

              return widget.chipBuilder?.call(chip, () => _removeChip(index)) ??
                  _buildDefaultChip(
                    chip,
                    isHighlighted,
                    isHighlighted ? highlightColor : chipColor,
                    () => _removeChip(index),
                  );
            }),

            // The actual input field
            IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 100),
                child: Focus(
                  onKeyEvent: (node, event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.backspace) {
                      _handleBackspace();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      hintText: _chips.isEmpty ? widget.hintText : '',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                    ),
                    onSubmitted: (value) => _tryCreateChip(value.trim()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultChip(
    String text,
    bool isHighlighted,
    Color backgroundColor,
    VoidCallback onDelete,
  ) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onDelete,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.close,
                size: 16,
                color: Colors.grey.shade600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
