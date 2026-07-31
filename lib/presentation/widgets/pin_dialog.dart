import 'package:flutter/material.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/extensions/theme_extensions.dart';
import '../../generated/app_localizations.dart';
import '../../domain/services/pin_service.dart';

class PinDialog extends StatefulWidget {
  final String title;
  final String? subtitle;

  const PinDialog({super.key, required this.title, this.subtitle});

  @override
  State<PinDialog> createState() => _PinDialogState();

  static Future<bool> verify(BuildContext context, {String? subtitle}) async {
    final pinService = PinService();
    final hasPin = await pinService.hasPin();
    if (!hasPin) return true; // No PIN set, allow action

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PinDialog(
        title: 'Enter PIN',
        subtitle: subtitle ?? 'Authentication required',
      ),
    );
    return result ?? false;
  }
}

class _PinDialogState extends State<PinDialog> {
  final _pinService = PinService();
  final List<String> _pin = [];
  String _error = '';

  void _onKeyPressed(String key) {
    if (_pin.length < 4) {
      setState(() {
        _pin.add(key);
        _error = '';
      });

      if (_pin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin.removeLast();
        _error = '';
      });
    }
  }

  Future<void> _verifyPin() async {
    final enteredPin = _pin.join();
    final isValid = await _pinService.verifyPin(enteredPin);

    if (isValid) {
      if (mounted) Navigator.pop(context, true);
    } else {
      setState(() {
        _error = 'Incorrect PIN';
        _pin.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: scheme.primaryContainer,
              child: Icon(Icons.lock_rounded, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              widget.title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (widget.subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.subtitle!,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            // PIN dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < _pin.length
                        ? scheme.primary
                        : scheme.outline.withValues(alpha: 0.35),
                  ),
                );
              }),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                _error,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xxl),
            // Keypad
            _buildKeypad(scheme),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad(ColorScheme scheme) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['1', '2', '3'].map((k) => _buildKey(k, scheme)).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['4', '5', '6'].map((k) => _buildKey(k, scheme)).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: ['7', '8', '9'].map((k) => _buildKey(k, scheme)).toList(),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 60),
            _buildKey('0', scheme),
            SizedBox(
              width: 60,
              child: IconButton(
                onPressed: _onBackspace,
                icon: const Icon(Icons.backspace_rounded),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(String key, ColorScheme scheme) {
    return Material(
      color: scheme.primaryContainer.withValues(alpha: 0.6),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () => _onKeyPressed(key),
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 60,
          height: 60,
          child: Center(
            child: Text(
              key,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
