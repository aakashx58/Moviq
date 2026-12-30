import 'package:material_ui/material_ui.dart';

import '../constants/app_icons.dart';
import '../theme/app_colors.dart';
import '../theme/app_font_weights.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Clean, minimal text field with an optional uppercase micro-label.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.maxLines,
    this.validator,
    this.onFieldSubmitted,
    this.onChanged,
    this.suffixText,
    this.suffixStyle,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final int? maxLines;
  final String? Function(String?)? validator;
  final void Function(String)? onFieldSubmitted;
  final void Function(String)? onChanged;
  final String? suffixText;
  final TextStyle? suffixStyle;
  final bool enabled;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscure = false;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(12),
              fontWeight: AppFontWeights.semiBold,
              color: c.textSecondary,
            ),
          ),
          SizedBox(height: context.h(8)),
        ],
        Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(context.sp(18)),
          child: InkWell(
            onTap: widget.enabled ? null : null,
            borderRadius: BorderRadius.circular(context.sp(18)),
            child: TextFormField(
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              textCapitalization: widget.textCapitalization,
              obscureText: widget.obscureText ? _obscure : false,
              maxLines: widget.maxLines,
              validator: widget.validator,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onFieldSubmitted,
              enabled: widget.enabled,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(14),
                fontWeight: AppFontWeights.medium,
                color: c.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: TextStyle(
                  color: c.textMuted,
                  fontSize: context.sp(14),
                  fontWeight: AppFontWeights.medium,
                ),
                prefixIcon: widget.prefixIcon != null
                    ? Icon(
                        widget.prefixIcon,
                        size: context.sp(20),
                        color: c.textMuted,
                      )
                    : null,
                suffixIcon: widget.obscureText
                    ? IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        tooltip: _obscure ? 'Show password' : 'Hide password',
                        icon: Icon(
                          _obscure
                              ? AppIcons.visibilityOff
                              : AppIcons.visibility,
                          size: context.sp(20),
                          color: c.textMuted,
                        ),
                      )
                    : widget.suffixIcon,
                suffixText: widget.suffixText,
                suffixStyle:
                    widget.suffixStyle ??
                    TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14),
                      fontWeight: AppFontWeights.semiBold,
                      color: c.textSecondary,
                    ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: context.w(16),
                  vertical: context.h(16),
                ),
                border: _border(context, c.outline),
                enabledBorder: _border(context, c.outline),
                focusedBorder: _border(context, c.brand, width: 1.6),
                errorBorder: _border(context, AppColors.danger),
                focusedErrorBorder: _border(
                  context,
                  AppColors.danger,
                  width: 1.6,
                ),
                filled: true,
                fillColor: c.surface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(
    BuildContext context,
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.sp(18)),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
