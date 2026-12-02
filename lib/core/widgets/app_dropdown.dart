import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class AppDropdown<T> extends StatelessWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabelBuilder;
  final void Function(T?)? onChanged;
  final bool isEnabled;
  final bool isLoading;
  final String? disabledHint;
  final String? emptyMessage;
  final String? Function(T?)? validator;

  const AppDropdown({
    super.key,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    required this.value,
    required this.items,
    required this.itemLabelBuilder,
    required this.onChanged,
    this.isEnabled = true,
    this.isLoading = false,
    this.disabledHint,
    this.emptyMessage,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = isEnabled && !isLoading;
    final bool isEmpty = items.isEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor = isDark ? Colors.white70 : AppColors.textSecondary(context);
    final fieldColor = active
        ? (isDark ? AppColors.surfaceDark : AppColors.surfaceLight)
        : (isDark ? AppColors.backgroundDark : AppColors.backgroundLight);
    final borderColor = isDark ? AppColors.dividerDark : AppColors.dividerLight;
    final valueColor = isDark ? Colors.white : AppColors.textPrimary(context);
    final hintColor = isDark ? Colors.white60 : const Color(0xFF64748B);
    final iconColor = isDark ? Colors.white70 : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: fieldColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<T>(
              value: items.contains(value) ? value : null,
              isExpanded: true,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  prefixIcon,
                  color: active ? iconColor : hintColor,
                  size: 22,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              hint: isLoading
                  ? const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0D3823),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Loading data...',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      !isEnabled
                          ? (disabledHint ?? hintText)
                          : (isEmpty
                                ? (emptyMessage ?? 'No options available')
                                : hintText),
                      style: TextStyle(fontSize: 14, color: hintColor),
                    ),
              icon: isLoading
                  ? const SizedBox.shrink()
                  : Icon(
                      Icons.arrow_drop_down_rounded,
                      color: active ? iconColor : hintColor,
                      size: 28,
                    ),
              items: active && !isEmpty
                  ? items.map((item) {
                      return DropdownMenuItem<T>(
                        value: item,
                        child: Text(
                          itemLabelBuilder(item),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: valueColor,
                          ),
                        ),
                      );
                    }).toList()
                  : null,
              onChanged: active && !isEmpty ? onChanged : null,
              validator: isEnabled ? validator : null,
            ),
          ),
        ),
        if (isEnabled && isEmpty && !isLoading && emptyMessage != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              emptyMessage!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFD97706),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
      ],
    );
  }
}
