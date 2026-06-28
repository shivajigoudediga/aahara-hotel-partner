import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isOutlined;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final Widget? icon;
  final bool isFullWidth;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
    this.height,
    this.padding,
    this.icon,
    this.isFullWidth = true,
  });

  @override
  Widget build(BuildContext context) {
    final buttonContent = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                isOutlined ? AppColors.primary : Colors.white,
              ),
            ),
          )
        : icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [icon!, const SizedBox(width: 8), Text(text)],
          )
        : Text(text);

    final baseButton = isOutlined
        ? OutlinedButton(
            onPressed: isLoading ? null : onPressed,
            style: OutlinedButton.styleFrom(
              padding:
                  padding ??
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              fixedSize: width != null && height != null
                  ? Size(width!, height!)
                  : null,
              minimumSize: const Size(0, 48),
            ),
            child: buttonContent,
          )
        : ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              padding:
                  padding ??
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              fixedSize: width != null && height != null
                  ? Size(width!, height!)
                  : null,
              minimumSize: const Size(0, 48),
            ),
            child: buttonContent,
          );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: baseButton);
    }
    return baseButton;
  }
}
