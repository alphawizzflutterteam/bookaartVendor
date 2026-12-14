import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/data/model/response/language_model.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';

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

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? _orange : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            children: [
              _LanguageFlag(languageModel: languageModel),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  languageModel.languageName ?? '',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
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

class _LanguageFlag extends StatelessWidget {
  final LanguageModel languageModel;

  const _LanguageFlag({required this.languageModel});

  @override
  Widget build(BuildContext context) {
    final isHindi = languageModel.languageCode == 'hi';

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: isHindi
          ? const Center(
              child: Text('🇮🇳', style: TextStyle(fontSize: 22)),
            )
          : Image.asset(
              languageModel.imageUrl ?? Images.unitedKingdom,
              fit: BoxFit.cover,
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
