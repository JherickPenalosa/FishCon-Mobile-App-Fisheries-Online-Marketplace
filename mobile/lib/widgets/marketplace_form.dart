import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'workspace_columns.dart';

/// Keep every field mounted so submission validates the whole form, even
/// when the user has scrolled past a required field.
class MarketplaceForm extends StatelessWidget {
  const MarketplaceForm({
    super.key,
    required this.formKey,
    this.banner,
    required this.firstTitle,
    required this.firstIcon,
    required this.first,
    required this.secondTitle,
    required this.secondIcon,
    required this.second,
  });

  final Widget? banner;
  final GlobalKey<FormState> formKey;
  final String firstTitle, secondTitle;
  final IconData firstIcon, secondIcon;
  final List<Widget> first, second;

  static bool validate(GlobalKey<FormState> key) {
    final errors = key.currentState!.validateGranularly();
    if (errors.isEmpty) return true;
    final field = errors.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (field.mounted) {
        Scrollable.ensureVisible(
          field.context,
          alignment: .18,
          duration: MediaQuery.disableAnimationsOf(field.context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
        );
      }
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final desktop = WorkspaceColumns.desktop(context);
    final palette = context.fishColors;
    Widget section(String title, IconData icon, List<Widget> children) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Material(
          color: palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: palette.border),
          ),
          child: Padding(
            padding: EdgeInsets.all(desktop ? 24 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(icon, color: palette.primary, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ...children,
              ],
            ),
          ),
        ),
      );
    }

    return Form(
      key: formKey,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(desktop ? 20 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?banner,
            WorkspaceColumns(
              children: [
                section(firstTitle, firstIcon, first),
                section(secondTitle, secondIcon, second),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class QuantityEstimate extends StatelessWidget {
  const QuantityEstimate({
    super.key,
    required this.quantity,
    required this.price,
    required this.label,
    required this.emptyHint,
  });
  final String quantity, price, label, emptyHint;

  @override
  Widget build(BuildContext context) {
    final kg = double.tryParse(quantity) ?? 0;
    final rate = double.tryParse(price) ?? 0;
    final cents = kg * rate * 100;
    final valid = kg > 0 && rate > 0 && cents.isFinite;
    final palette = context.fishColors;
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          color: palette.selectedBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: palette.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            if (valid)
              Text(
                '₱${(cents.roundToDouble() / 100).toStringAsFixed(2)}',
                style: TextStyle(
                  color: palette.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              Text(
                emptyHint,
                style: TextStyle(color: palette.textSecondary, height: 1.45),
              ),
          ],
        ),
      ),
    );
  }
}
