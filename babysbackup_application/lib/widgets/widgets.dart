import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Soft pink -> blue gradient like the logo background.
class GradientBg extends StatelessWidget {
  final Widget child;
  const GradientBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFEEF4), Color(0xFFF3F1FB), Color(0xFFE8F3FD)],
        ),
      ),
      child: child,
    );
  }
}

class LogoHeader extends StatelessWidget {
  final double size;
  const LogoHeader({super.key, this.size = 180});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Image.asset('assets/images/logo.png', width: size, height: size, fit: BoxFit.cover),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
    this.color = AppColors.pink,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
            : Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

/// Shows a bundled asset image, or an uploaded one from the server.
class ProductImage extends StatelessWidget {
  final String path;
  final double? height;
  final BoxFit fit;
  const ProductImage({super.key, required this.path, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      height: height,
      color: AppColors.softBlue,
      child: const Center(child: Icon(Icons.child_friendly, size: 48, color: AppColors.blue)),
    );
    if (path.startsWith('assets/')) {
      return Image.asset(path,
          height: height, width: double.infinity, fit: fit,
          errorBuilder: (_, __, ___) => fallback);
    }
    return Image.network('$baseUrl/$path',
        height: height, width: double.infinity, fit: fit,
        errorBuilder: (_, __, ___) => fallback);
  }
}

String money(num v) => 'KES ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

Color statusColor(String s) {
  switch (s) {
    case 'shipped':
      return AppColors.blue;
    case 'return_requested':
      return AppColors.yellow;
    case 'returned':
      return AppColors.lavender;
    default:
      return AppColors.pink;
  }
}

String statusLabel(String s) {
  switch (s) {
    case 'shipped':
      return 'Shipped';
    case 'return_requested':
      return 'Return requested';
    case 'returned':
      return 'Returned';
    default:
      return 'Pending';
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(color: statusColor(status), borderRadius: BorderRadius.circular(20)),
      child: Text(statusLabel(status),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
