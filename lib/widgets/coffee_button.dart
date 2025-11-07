import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../main.dart';

/// Modern coffee-themed button with various styles
class CoffeeButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final CoffeeButtonStyle style;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final double? height;

  const CoffeeButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.style = CoffeeButtonStyle.primary,
    this.icon,
    this.isLoading = false,
    this.width,
    this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final buttonHeight = height ?? 56.0;
    
    return SizedBox(
      width: width,
      height: buttonHeight,
      child: _buildButton(context),
    );
  }

  Widget _buildButton(BuildContext context) {
    switch (style) {
      case CoffeeButtonStyle.primary:
        return _buildPrimaryButton(context);
      case CoffeeButtonStyle.secondary:
        return _buildSecondaryButton(context);
      case CoffeeButtonStyle.outline:
        return _buildOutlineButton(context);
      case CoffeeButtonStyle.text:
        return _buildTextButton(context);
      case CoffeeButtonStyle.gradient:
        return _buildGradientButton(context);
    }
  }

  Widget _buildPrimaryButton(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: kCoffeeBean,
        foregroundColor: kFoam,
        elevation: 4,
        shadowColor: kEspresso.withOpacity(0.3),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildSecondaryButton(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: kCaramel,
        foregroundColor: kFoam,
        elevation: 3,
        shadowColor: kCaramel.withOpacity(0.4),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlineButton(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: kCoffeeBean,
        side: BorderSide(color: kCoffeeBean, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton(BuildContext context) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: kCoffeeBean,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildGradientButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [kCoffeeBean, kMocha],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: kEspresso.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            child: _buildButtonContent(color: kFoam),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent({Color? color}) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color ?? kFoam),
        ),
      );
    }

    final content = <Widget>[];
    
    if (icon != null) {
      content.add(Icon(icon, size: 20));
      content.add(const SizedBox(width: 8));
    }
    
    content.add(
      Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: color,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: content,
    );
  }
}

enum CoffeeButtonStyle {
  primary,
  secondary,
  outline,
  text,
  gradient,
}

/// Icon button with coffee theme
class CoffeeIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;

  const CoffeeIconButton({
    Key? key,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 48,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? kCoffeeBean,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: kEspresso.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon),
        color: iconColor ?? kFoam,
        onPressed: onPressed,
        iconSize: size * 0.5,
      ),
    );
  }
}
