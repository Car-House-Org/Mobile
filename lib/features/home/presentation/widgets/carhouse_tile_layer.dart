import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class CarHouseTileLayer extends StatelessWidget {
  const CarHouseTileLayer({super.key});

  static const String _tileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String _userAgentPackageName = 'com.carhouse.car_house_app';

  static const ColorFilter _darkModeColorFilter = ColorFilter.matrix(<double>[
    0.517, -1.287, -0.130, 0, 248,
    -0.383, -0.387, -0.130, 0, 248,
    -0.383, -1.287, 0.770, 0, 252,
    0, 0, 0, 1, 0,
  ]);

  static Widget _darkTileBuilder(
    BuildContext context,
    Widget tileWidget,
    TileImage tile,
  ) {
    return ColorFiltered(
      colorFilter: _darkModeColorFilter,
      child: tileWidget,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TileLayer(
      urlTemplate: _tileUrlTemplate,
      userAgentPackageName: _userAgentPackageName,
      tileBuilder: isDark ? _darkTileBuilder : null,
    );
  }
}
