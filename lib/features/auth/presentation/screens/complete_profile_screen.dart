import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/utils/date_formatter.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/core/widgets/onboarding_step_progress.dart';
import 'package:car_house_app/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:car_house_app/features/auth/logic/auth_cubit.dart';
import 'package:car_house_app/features/auth/logic/auth_state.dart';
import 'package:car_house_app/features/auth/presentation/widgets/egyptian_phone_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (context) => AuthCubit(
        sessionCubit: context.read<SessionCubit>(),
      ),
      child: const _CompleteProfileView(),
    );
  }
}

class _CompleteProfileView extends StatefulWidget {
  const _CompleteProfileView();

  @override
  State<_CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<_CompleteProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final currentUser = MockAuthRepository.instance.currentUser ??
        context.read<SessionCubit>().currentUser;
    if (currentUser != null) {
      final phone = currentUser.phoneNumber;
      if (phone != null && phone.isNotEmpty) {
        _phoneController.text = phone.replaceFirst(RegExp(r'^\+20'), '');
      }
      final dob = currentUser.dateOfBirth;
      if (dob != null) {
        _dobController.text = DateFormatter.formatDayMonthYear(dob);
        context.read<AuthCubit>().selectBirthDate(dob);
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final maxAllowedDate = DateTime(now.year - 18, now.month, now.day);
    final currentSelected = context.read<AuthCubit>().state.selectedBirthDate;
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

    context.read<AuthCubit>().selectBirthDate(picked);
    _dobController.text = DateFormatter.formatDayMonthYear(picked);
  }

  void _onContinue() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().completeProfile(
      phoneDigits: _phoneController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == AuthStatus.profileCompleted) {
          context.push(Routes.addVehicle, extra: true);
        } else if (state.status == AuthStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.largeGap,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const OnboardingStepProgress(currentStep: 1, totalSteps: 2),
                  SizedBox(height: AppSpacing.extraLargeGap),
                  Text(
                    'Complete Your Profile',
                    style: textTheme.headlineLarge,
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  Text(
                    'Add your Egyptian phone number and date of birth for Smart Gate verification and account security.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.extraLargeGap),
                  EgyptianPhoneField(controller: _phoneController),
                  SizedBox(height: AppSpacing.standardGap),
                  CustomTextField(
                    label: 'Date of Birth',
                    hintText: 'Select your birth date',
                    prefixIcon: IconsaxPlusLinear.calendar_1,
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
                  SizedBox(height: AppSpacing.extraLargeGap),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.status == AuthStatus.loading,
                    builder: (context, isLoading) {
                      return CustomPrimaryButton(
                        text: 'Continue',
                        trailingIcon: IconsaxPlusLinear.arrow_right,
                        isLoading: isLoading,
                        onPressed: _onContinue,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
