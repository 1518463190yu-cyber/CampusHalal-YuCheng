import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDanger;
  final bool isLoading;
  final bool isDisabled;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final double? width;
  final double? height;
  final double? fontSize;
  final double radius;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isPrimary = true,
    this.isDanger = false,
    this.isLoading = false,
    this.isDisabled = false,
    this.prefixIcon,
    this.suffixIcon,
    this.width,
    this.height,
    this.fontSize,
    this.radius = AppConstants.radiusMD,
  });

  factory AppButton.secondary({
    Key? key,
    required String text,
    VoidCallback? onPressed,
    IconData? prefixIcon,
    IconData? suffixIcon,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      isPrimary: false,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }

  factory AppButton.danger({
    Key? key,
    required String text,
    VoidCallback? onPressed,
  }) {
    return AppButton(
      key: key,
      text: text,
      onPressed: onPressed,
      isDanger: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = !isDisabled && !isLoading && onPressed != null;
    final bgColor = isDanger
        ? AppColors.error
        : isPrimary
            ? AppColors.primaryGreen
            : Colors.transparent;
    final fgColor = isDanger
        ? AppColors.textWhite
        : isPrimary
            ? AppColors.textWhite
            : AppColors.primaryGreen;

    final style = isPrimary || isDanger
        ? ElevatedButton.styleFrom(
            backgroundColor: isActive ? bgColor : AppColors.disabled,
            foregroundColor: fgColor,
            padding: EdgeInsets.symmetric(
              vertical: height != null
                  ? (height! - AppConstants.buttonHeight) / 2
                  : 0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
            elevation: 0,
            minimumSize: Size(width ?? double.infinity,
                height ?? AppConstants.buttonHeight),
            disabledBackgroundColor: AppColors.disabled,
          )
        : OutlinedButton.styleFrom(
            foregroundColor: isActive ? fgColor : AppColors.disabled,
            padding: EdgeInsets.symmetric(
              vertical: height != null
                  ? (height! - AppConstants.buttonHeight) / 2
                  : 0,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
            side: BorderSide(
              color: isActive ? fgColor : AppColors.disabled,
            ),
            minimumSize: Size(width ?? double.infinity,
                height ?? AppConstants.buttonHeight),
          );

    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prefixIcon != null) ...[
          Icon(prefixIcon, size: 18),
          const SizedBox(width: AppConstants.spacingSM),
        ],
        if (isLoading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(fgColor),
            ),
          )
        else
          Text(
            text,
            style: AppTextStyles.button.copyWith(
              color: fgColor,
              fontSize: fontSize,
            ),
          ),
        if (suffixIcon != null) ...[
          const SizedBox(width: AppConstants.spacingSM),
          Icon(suffixIcon, size: 18),
        ],
      ],
    );

    return isPrimary || isDanger
        ? ElevatedButton(
            onPressed: isActive ? onPressed : null,
            style: style,
            child: child,
          )
        : OutlinedButton(
            onPressed: isActive ? onPressed : null,
            style: style,
            child: child,
          );
  }
}
