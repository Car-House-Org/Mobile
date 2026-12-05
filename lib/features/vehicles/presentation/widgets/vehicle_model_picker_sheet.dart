import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/features/home/logic/garage_search_matcher.dart';
import 'package:car_house_app/features/vehicles/data/egyptian_car_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

Future<String?> showVehicleModelPickerSheet(
  BuildContext context, {
  String? selectedModel,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (sheetContext) => VehicleModelPickerSheet(
      selectedModel: selectedModel,
    ),
  );
}

class VehicleModelPickerSheet extends StatefulWidget {
  const VehicleModelPickerSheet({
    super.key,
    this.selectedModel,
  });

  final String? selectedModel;

  @override
  State<VehicleModelPickerSheet> createState() =>
      _VehicleModelPickerSheetState();
}

class _VehicleModelPickerSheetState extends State<VehicleModelPickerSheet> {
  final _searchController = TextEditingController();
  final _customModelController = TextEditingController();

  String _query = '';
  CarBrandEntry? _selectedBrand;
  bool _showCustomInput = false;
  String? _customError;

  @override
  void dispose() {
    _searchController.dispose();
    _customModelController.dispose();
    super.dispose();
  }

  List<String> _searchResults() {
    final trimmed = _query.trim();
    if (trimmed.isEmpty) {
      return const [];
    }
    final scored = <({String model, int score})>[];
    for (final fullModel in EgyptianCarCatalog.allFullModels) {
      final score = SmartSearchMatcher.scoreTextMatch(fullModel, trimmed);
      if (score > 0) {
        scored.add((model: fullModel, score: score));
      }
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((entry) => entry.model).toList();
  }

  void _confirmCustomModel(CarBrandEntry brand) {
    final error = EgyptianCarCatalog.validateCustomModel(
      _customModelController.text,
    );
    if (error != null) {
      setState(() => _customError = error);
      return;
    }
    final fullModel = brand.formatFullModel(_customModelController.text.trim());
    Navigator.of(context).pop(fullModel);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isSearching = _query.trim().isNotEmpty;
    final searchMatches = _searchResults();

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide(color: palette.borderSubtle, width: 1),
    );

    return FractionallySizedBox(
      heightFactor: 0.82,
      child: Container(
        decoration: BoxDecoration(
          color: palette.bgSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          border: Border(
            top: BorderSide(color: palette.borderSubtle, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontalPadding,
              12.h,
              AppSpacing.screenHorizontalPadding,
              16.h + bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: palette.borderSubtle,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    if (!isSearching && _selectedBrand != null)
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _selectedBrand = null;
                            _showCustomInput = false;
                            _customError = null;
                            _customModelController.clear();
                          });
                        },
                        padding: EdgeInsets.all(6.r),
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          IconsaxPlusLinear.arrow_left,
                          size: 20.r,
                          color: palette.textPrimary,
                        ),
                      )
                    else
                      SizedBox(width: 32.w),
                    Expanded(
                      child: Text(
                        !isSearching && _selectedBrand != null
                            ? '${_selectedBrand!.brand} Models'
                            : 'Select Vehicle Model',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    SizedBox(width: 32.w),
                  ],
                ),
                SizedBox(height: AppSpacing.standardGap),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.textPrimary,
                  ),
                  cursorColor: palette.brandPrimary,
                  decoration: InputDecoration(
                    hintText: 'Search brand or model...',
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                    filled: true,
                    fillColor: palette.bgPrimary,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    prefixIcon: Icon(
                      IconsaxPlusLinear.search_normal,
                      size: 18.r,
                      color: palette.textSecondary,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: Icon(
                              IconsaxPlusLinear.close_circle,
                              size: 18.r,
                              color: palette.textSecondary,
                            ),
                          )
                        : null,
                    border: inputBorder,
                    enabledBorder: inputBorder,
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: palette.brandPrimary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Expanded(
                  child: isSearching
                      ? _buildSearchList(searchMatches)
                      : _selectedBrand == null
                          ? _buildBrandsList()
                          : _buildModelsList(_selectedBrand!),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchList(List<String> matches) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    if (matches.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                IconsaxPlusLinear.car,
                size: 38.r,
                color: palette.textSecondary,
              ),
              SizedBox(height: 10.h),
              Text(
                'No matching vehicle models found',
                textAlign: TextAlign.center,
                style: textTheme.titleSmall,
              ),
              SizedBox(height: 4.h),
              Text(
                'Clear search to browse brands or add a custom model under a brand.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: matches.length,
      separatorBuilder: (context, index) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final fullModel = matches[index];
        final isSelected = widget.selectedModel?.trim() == fullModel;
        return _ModelOptionTile(
          label: fullModel,
          isSelected: isSelected,
          onTap: () => Navigator.of(context).pop(fullModel),
        );
      },
    );
  }

  Widget _buildBrandsList() {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      itemCount: EgyptianCarCatalog.brands.length,
      separatorBuilder: (context, index) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final entry = EgyptianCarCatalog.brands[index];

        return Material(
          color: palette.bgPrimary,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedBrand = entry;
                _showCustomInput = false;
                _customError = null;
                _customModelController.clear();
              });
            },
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: palette.borderSubtle, width: 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${entry.models.length} models',
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    IconsaxPlusLinear.arrow_right_3,
                    size: 18.r,
                    color: palette.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelsList(CarBrandEntry brand) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      itemCount: brand.models.length + 1,
      separatorBuilder: (context, index) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        if (index < brand.models.length) {
          final fullModel = brand.formatFullModel(brand.models[index]);
          final isSelected = widget.selectedModel?.trim() == fullModel;
          return _ModelOptionTile(
            label: fullModel,
            isSelected: isSelected,
            onTap: () => Navigator.of(context).pop(fullModel),
          );
        }

        if (!_showCustomInput) {
          return Material(
            color: palette.bgPrimary,
            borderRadius: BorderRadius.circular(12.r),
            child: InkWell(
              onTap: () => setState(() => _showCustomInput = true),
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: palette.brandPrimary.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      IconsaxPlusLinear.edit_2,
                      size: 18.r,
                      color: palette.brandPrimary,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        'Other ${brand.brand} Model',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: palette.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final customBorder = OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(
            color: _customError != null
                ? palette.accentDanger
                : palette.borderSubtle,
            width: 1,
          ),
        );

        return Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: palette.bgPrimary,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Other ${brand.brand} Model',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 10.h),
              TextField(
                controller: _customModelController,
                onChanged: (_) {
                  if (_customError != null) {
                    setState(() => _customError = null);
                  }
                },
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _confirmCustomModel(brand),
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textPrimary,
                ),
                cursorColor: palette.brandPrimary,
                decoration: InputDecoration(
                  hintText: 'Enter model name',
                  hintStyle: textTheme.bodyMedium?.copyWith(
                    color: palette.textSecondary,
                  ),
                  errorText: _customError,
                  filled: true,
                  fillColor: palette.bgSurface,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  border: customBorder,
                  enabledBorder: customBorder,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: _customError != null
                          ? palette.accentDanger
                          : palette.brandPrimary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              CustomPrimaryButton(
                text: 'Confirm Model',
                onPressed: () => _confirmCustomModel(brand),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModelOptionTile extends StatelessWidget {
  const _ModelOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected
          ? palette.brandPrimary.withValues(alpha: 0.08)
          : palette.bgPrimary,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isSelected ? palette.brandPrimary : palette.borderSubtle,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: palette.textPrimary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected) ...[
                SizedBox(width: 8.w),
                Icon(
                  IconsaxPlusBold.tick_circle,
                  size: 18.r,
                  color: palette.brandPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
