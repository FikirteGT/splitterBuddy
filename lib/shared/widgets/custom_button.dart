import 'package:flutter/material.dart';
import 'package:splitterbuddy/core/constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final double? width;
  final double height;
  final double? fontSize;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.width,
    this.height = 52,
    this.fontSize,
    this.iconSize,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBgColor = backgroundColor ?? (isOutlined ? Colors.transparent : AppColors.primary);
    final effectiveTextColor = textColor ?? (isOutlined ? AppColors.textPrimary : Colors.white);
    final effectiveFontSize = fontSize ?? (height <= 44 ? 13.5 : 16.0);
    final effectiveIconSize = iconSize ?? (height <= 44 ? 18.0 : 20.0);
    final effectivePadding = padding ?? (height <= 44
        ? const EdgeInsets.symmetric(horizontal: 12, vertical: 0)
        : const EdgeInsets.symmetric(horizontal: 18, vertical: 12));

    Widget childContent;
    if (isLoading) {
      childContent = SizedBox(
        width: height <= 44 ? 18 : 22,
        height: height <= 44 ? 18 : 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
        ),
      );
    } else if (icon != null) {
      childContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: effectiveIconSize, color: effectiveTextColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: effectiveTextColor,
                fontSize: effectiveFontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      );
    } else {
      childContent = Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: effectiveTextColor,
          fontSize: effectiveFontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      );
    }

    if (isOutlined) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            padding: effectivePadding,
            minimumSize: Size(width ?? 0, height),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: effectiveTextColor,
            backgroundColor: backgroundColor != null
                ? backgroundColor!.withValues(alpha: 0.08)
                : Colors.transparent,
            side: BorderSide(
              color: backgroundColor ?? AppColors.cardBorder,
              width: 1.5,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: childContent,
        ),
      );
    }

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: effectivePadding,
          minimumSize: Size(width ?? 0, height),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: effectiveBgColor,
          foregroundColor: effectiveTextColor,
          disabledBackgroundColor: effectiveBgColor.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: childContent,
      ),
    );
  }
}
