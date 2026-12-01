import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Reusable high-quality medical image widget with graceful loading
/// and an elegant medical fallback when network is unavailable.
class MedicalImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final Color fallbackColor;

  const MedicalImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.medical_services_outlined,
    this.fallbackColor = AppTheme.medicalBlue,
  });

  @override
  Widget build(BuildContext context) {
    Widget imageWidget;

    if (url != null && url!.trim().isNotEmpty) {
      final trimmedUrl = url!.trim();

      // 1. Assets
      if (trimmedUrl.startsWith('assets/')) {
        imageWidget = Image.asset(
          trimmedUrl,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => _buildFallback(),
        );
      }
      // 2. Base64 Data URI
      else if (trimmedUrl.startsWith('data:')) {
        try {
          final commaIndex = trimmedUrl.indexOf(',');
          final base64Str = commaIndex != -1 ? trimmedUrl.substring(commaIndex + 1) : trimmedUrl;
          final bytes = base64Decode(base64Str);
          imageWidget = Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          );
        } catch (_) {
          imageWidget = _buildFallback();
        }
      }
      // 3. Local file path (on Android/iOS/Desktop)
      else if (!kIsWeb && (trimmedUrl.startsWith('/') || trimmedUrl.startsWith('file://') || trimmedUrl.contains(r':\'))) {
        try {
          final filePath = trimmedUrl.startsWith('file://') ? trimmedUrl.substring(7) : trimmedUrl;
          final file = File(filePath);
          if (file.existsSync()) {
            imageWidget = Image.file(
              file,
              width: width,
              height: height,
              fit: fit,
              errorBuilder: (context, error, stackTrace) => _buildFallback(),
            );
          } else {
            imageWidget = _buildFallback();
          }
        } catch (_) {
          imageWidget = _buildFallback();
        }
      }
      // 4. Network URL
      else {
        imageWidget = Image.network(
          trimmedUrl,
          width: width,
          height: height,
          fit: fit,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildPlaceholder();
          },
          errorBuilder: (context, error, stackTrace) => _buildFallback(),
        );
      }
    } else {
      imageWidget = _buildFallback();
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: imageWidget,
      );
    }
    return imageWidget;
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF1F5F9),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.0,
            valueColor: AlwaysStoppedAnimation<Color>(fallbackColor.withValues(alpha: 0.5)),
          ),
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            fallbackColor.withValues(alpha: 0.12),
            fallbackColor.withValues(alpha: 0.22),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          fallbackIcon,
          size: (height != null) ? (height! * 0.38).clamp(24.0, 48.0) : 32.0,
          color: fallbackColor.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

