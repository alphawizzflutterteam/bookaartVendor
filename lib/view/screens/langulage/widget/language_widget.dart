import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/language_model.dart';

class LanguageListTile extends StatelessWidget {
  final LanguageModel languageModel;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  static const Color _orange = Color(0xFFE67E22);

  const LanguageListTile({
    Key? key,
    required this.languageModel,
    required this.index,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  /// English name shown under the native language name.
  static String? _englishName(String? code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'hi':
        return 'Hindi';
      case 'ar':
        return 'Arabic';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = languageModel.languageName ?? '';
    final english = _englishName(languageModel.languageCode);
    final showSubtitle = english != null && english != name;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? _orange.withValues(alpha: 0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? _orange : const Color(0xFFEEEEEE),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isSelected ? 0.03 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _LanguageBadge(
                languageCode: languageModel.languageCode,
                isSelected: isSelected,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? _orange : const Color(0xFF1A1A1A),
                      ),
                    ),
                    if (showSubtitle) ...[
                      const SizedBox(height: 2),
                      Text(
                        english!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8A8A8A),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _SelectionIndicator(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round badge with the language's script letter (A / अ / ع).
class _LanguageBadge extends StatelessWidget {
  final String? languageCode;
  final bool isSelected;

  static const Color _orange = Color(0xFFE67E22);

  const _LanguageBadge({required this.languageCode, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final String letter;
    switch (languageCode) {
      case 'hi':
        letter = 'अ';
        break;
      case 'ar':
        letter = 'ع';
        break;
      default:
        letter = 'A';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? _orange : const Color(0xFFF3F3F3),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: isSelected ? Colors.white : const Color(0xFF4A4A4A),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  final bool isSelected;

  static const Color _orange = Color(0xFFE67E22);

  const _SelectionIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      return Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: _orange,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 16),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFBDBDBD), width: 1.5),
      ),
    );
  }
}
