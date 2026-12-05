import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/utils/date_formatter.dart';
import 'package:car_house_app/core/widgets/app_snack_bar.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/features/auth/data/models/user_model.dart';
import 'package:car_house_app/features/auth/logic/auth_cubit.dart';
import 'package:car_house_app/features/auth/presentation/widgets/egyptian_phone_field.dart';
import 'package:car_house_app/features/profile/logic/edit_profile_cubit.dart';
import 'package:car_house_app/features/profile/logic/edit_profile_state.dart';
import 'package:car_house_app/features/profile/presentation/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionCubit = context.read<SessionCubit>();
    final user = sessionCubit.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Profile')),
        body: const SizedBox.shrink(),
      );
    }

    return BlocProvider<EditProfileCubit>(
      create: (_) => EditProfileCubit(
        sessionCubit: sessionCubit,
        initialUser: user,
      ),
      child: _EditProfileView(initialUser: user),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView({required this.initialUser});

  final UserModel initialUser;

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  final _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = widget.initialUser;
    _firstNameController.text = user.firstName;
    _lastNameController.text = user.lastName;
    _emailController.text = user.email;
    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
      _phoneController.text =
          user.phoneNumber!.replaceFirst(RegExp(r'^\+20'), '');
    }
    if (user.dateOfBirth != null) {
      _dobController.text = DateFormatter.formatDayMonthYear(user.dateOfBirth!);
    }
    _firstNameController.addListener(_onFieldChanged);
    _lastNameController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _firstNameController.removeListener(_onFieldChanged);
    _lastNameController.removeListener(_onFieldChanged);
    _phoneController.removeListener(_onFieldChanged);
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  String _normalizeDigits(String raw) => raw.replaceAll(RegExp(r'[^0-9]'), '');

  bool _isSameDate(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return true;
    }
    if (a == null || b == null) {
      return false;
    }
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _hasChanges(EditProfileState state) {
    final initial = widget.initialUser;
    final initialPhoneDigits = _normalizeDigits(
      (initial.phoneNumber ?? '').replaceFirst(RegExp(r'^\+20'), ''),
    );
    final currentPhoneDigits = _normalizeDigits(_phoneController.text);

    return _firstNameController.text.trim() != initial.firstName.trim() ||
        _lastNameController.text.trim() != initial.lastName.trim() ||
        currentPhoneDigits != initialPhoneDigits ||
        !_isSameDate(state.selectedBirthDate, initial.dateOfBirth) ||
        (state.avatarPath ?? '') != (initial.avatarPath ?? '');
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.profile);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        context.read<EditProfileCubit>().setAvatarPath(picked.path);
      }
    } on PlatformException {
      if (!mounted) {
        return;
      }
      AppSnackBar.showError(context, 'Unable to access photo right now.');
    }
  }

  Future<void> _showAvatarPickerSheet(bool hasAvatar) async {
    final action = await showModalBottomSheet<_AvatarPickerAction>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) => _AvatarPickerSheet(hasAvatar: hasAvatar),
    );
    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case _AvatarPickerAction.gallery:
        await _pickImage(ImageSource.gallery);
      case _AvatarPickerAction.camera:
        await _pickImage(ImageSource.camera);
      case _AvatarPickerAction.remove:
        context.read<EditProfileCubit>().removeAvatar();
    }
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final maxAllowedDate = DateTime(now.year - 18, now.month, now.day);
    final currentSelected =
        context.read<EditProfileCubit>().state.selectedBirthDate;
    final defaultInitial = DateTime(2005, 1, 1);
    final initialDate = currentSelected ??
        (defaultInitial.isAfter(maxAllowedDate)
            ? maxAllowedDate
            : defaultInitial);

    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1930, 1, 1),
      lastDate: maxAllowedDate,
      initialDate: initialDate,
    );

    if (picked == null || !mounted) {
      return;
    }

    context.read<EditProfileCubit>().selectBirthDate(picked);
    _dobController.text = DateFormatter.formatDayMonthYear(picked);
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<EditProfileCubit>().saveChanges(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneDigits: _phoneController.text,
    );
  }

  String _currentInitials() {
    final trimmed = _firstNameController.text.trim();
    if (trimmed.isEmpty) {
      return widget.initialUser.initials;
    }
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);

    return BlocListener<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == EditProfileStatus.saved) {
          AppSnackBar.showSuccess(context, 'Profile updated successfully');
          _onBack();
        } else if (state.status == EditProfileStatus.failure &&
            state.errorMessage != null) {
          AppSnackBar.showError(context, state.errorMessage!);
        }
      },
      child: BlocBuilder<EditProfileCubit, EditProfileState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              leading: IconButton(
                onPressed: _onBack,
                icon: Icon(
                  IconsaxPlusLinear.arrow_left,
                  size: 22.r,
                  color: palette.textPrimary,
                ),
              ),
              title: const Text('Edit Profile'),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontalPadding,
                AppSpacing.standardGap,
                AppSpacing.screenHorizontalPadding,
                24.h,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      Center(
                        child: GestureDetector(
                          onTap: () =>
                              _showAvatarPickerSheet(state.avatarPath != null),
                          child: SizedBox(
                            width: 96.w,
                            height: 96.w,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                UserAvatar(
                                  initials: _currentInitials(),
                                  avatarPath: state.avatarPath,
                                  size: 96.w,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 32.w,
                                    height: 32.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: palette.brandPrimary,
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .scaffoldBackgroundColor,
                                        width: 2.5.w,
                                      ),
                                    ),
                                    child: Center(
                                      child: Icon(
                                        IconsaxPlusBold.camera,
                                        size: 16.r,
                                        color: AppColors.onBrandPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.largeGap),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'First Name',
                              hintText: 'First name',
                              prefixIcon: IconsaxPlusLinear.user,
                              controller: _firstNameController,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  AuthCubit.validateName(value, 'First name'),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: CustomTextField(
                              label: 'Last Name',
                              hintText: 'Last name',
                              prefixIcon: IconsaxPlusLinear.user,
                              controller: _lastNameController,
                              textInputAction: TextInputAction.next,
                              validator: (value) =>
                                  AuthCubit.validateName(value, 'Last name'),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      Opacity(
                        opacity: 0.72,
                        child: CustomTextField(
                          label: 'Email Address',
                          hintText: 'name@example.com',
                          prefixIcon: IconsaxPlusLinear.sms,
                          suffixIcon: Icon(
                            IconsaxPlusLinear.lock,
                            size: 18.r,
                            color: palette.textSecondary,
                          ),
                          controller: _emailController,
                          readOnly: true,
                        ),
                      ),
                      SizedBox(height: AppSpacing.standardGap),
                      EgyptianPhoneField(controller: _phoneController),
                      SizedBox(height: AppSpacing.standardGap),
                      CustomTextField(
                        label: 'Date of Birth',
                        hintText: 'Select your birth date',
                        prefixIcon: IconsaxPlusLinear.calendar_1,
                        prefixIconColor: palette.brandPrimary,
                        suffixIcon: Icon(
                          IconsaxPlusLinear.arrow_down_1,
                          size: 18.r,
                          color: palette.textSecondary,
                        ),
                        controller: _dobController,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Date of birth is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            bottomNavigationBar: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.bgSurface,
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
                    16.h,
                  ),
                  child: CustomPrimaryButton(
                    text: 'Save Changes',
                    isLoading: state.status == EditProfileStatus.saving,
                    onPressed: _hasChanges(state) ? _onSave : null,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _AvatarPickerAction { gallery, camera, remove }

class _AvatarPickerSheet extends StatelessWidget {
  const _AvatarPickerSheet({required this.hasAvatar});

  final bool hasAvatar;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
            AppSpacing.largeGap,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: palette.borderSubtle,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              SizedBox(height: AppSpacing.standardGap),
              Text('Profile Photo', style: textTheme.titleLarge),
              SizedBox(height: AppSpacing.standardGap),
              _AvatarSheetOption(
                icon: IconsaxPlusLinear.gallery,
                label: 'Choose from Gallery',
                onTap: () =>
                    Navigator.of(context).pop(_AvatarPickerAction.gallery),
              ),
              SizedBox(height: 10.h),
              _AvatarSheetOption(
                icon: IconsaxPlusLinear.camera,
                label: 'Take a Photo',
                onTap: () =>
                    Navigator.of(context).pop(_AvatarPickerAction.camera),
              ),
              if (hasAvatar) ...[
                SizedBox(height: 10.h),
                _AvatarSheetOption(
                  icon: IconsaxPlusLinear.trash,
                  label: 'Remove Photo',
                  isDestructive: true,
                  onTap: () =>
                      Navigator.of(context).pop(_AvatarPickerAction.remove),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarSheetOption extends StatelessWidget {
  const _AvatarSheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final color = isDestructive ? palette.accentDanger : palette.textPrimary;
    final iconColor =
        isDestructive ? palette.accentDanger : palette.brandPrimary;

    return Material(
      color: palette.bgPrimary,
      borderRadius: AppSpacing.buttonBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.buttonBorderRadius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: AppSpacing.buttonBorderRadius,
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20.r, color: iconColor),
              SizedBox(width: 12.w),
              Text(
                label,
                style: textTheme.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
