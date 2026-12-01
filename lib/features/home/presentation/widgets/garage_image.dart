import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class GarageImage extends StatelessWidget {
  const GarageImage({
    super.key,
    required this.imagePath,
    required this.isNetworkImage,
    required this.borderRadius,
    this.width,
    this.height,
    this.dimmed = false,
  });

  final String imagePath;
  final bool isNetworkImage;
  final BorderRadius borderRadius;
  final double? width;
  final double? height;
  final bool dimmed;

  Widget _buildFallback() {
    return Image.asset(
      AppAssets.garagePlaceholder,
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget imageWidget = isNetworkImage
        ? Image.network(
            imagePath,
            width: width,
            height: height,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                return child;
              }
              return _buildFallback();
            },
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          )
        : Image.asset(
            imagePath,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          );

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            imageWidget,
            if (dimmed)
              ColoredBox(
                color: AppColors.shadow.withValues(alpha: 0.45),
              ),
          ],
        ),
      ),
    );
  }
}
