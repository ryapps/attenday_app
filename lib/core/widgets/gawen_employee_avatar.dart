import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_colors.dart';
import 'gawen_image.dart';

class GawenEmployeeAvatar extends StatelessWidget {
  const GawenEmployeeAvatar({
    required this.employeeId,
    required this.name,
    required this.imageUrl,
    this.size = 40,
    super.key,
  });

  final String employeeId;
  final String name;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.avatarPalette[_stableColorIndex(employeeId)];
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part.characters.first.toUpperCase())
        .join();
    final image = imageUrl?.trim();

    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircleAvatar(
              radius: size / 2,
              backgroundColor: color.$1,
              child: Text(
                initials.isEmpty ? '?' : initials,
                style: TextStyle(
                  color: color.$2,
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (image != null && image.isNotEmpty)
              GawenImage(
                source: image,
                width: size,
                height: size,
                fit: BoxFit.cover,
                assetFallback: null,
              ),
          ],
        ),
      ),
    );
  }

  static int _stableColorIndex(String employeeId) {
    var hash = 0;
    for (final codeUnit in employeeId.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7FFFFFFF;
    }
    return hash % AppColors.avatarPalette.length;
  }
}
