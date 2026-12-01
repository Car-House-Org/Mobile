import 'package:car_house_app/core/constants/app_assets.dart';
import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/core/widgets/radial_glow.dart';
import 'package:car_house_app/features/auth/logic/auth_cubit.dart';
import 'package:car_house_app/features/auth/logic/auth_state.dart';
import 'package:car_house_app/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (_) => AuthCubit(),
      child: const _ForgotPasswordView(),
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.signIn);
    }
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendResetCode(
      identifier: _identifierController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == AuthStatus.resetCodeSent) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Reset code sent! Check your inbox or SMS.'),
              ),
            );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontalPadding,
              vertical: AppSpacing.standardGap,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: _onBack,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: Icon(
                        IconsaxPlusLinear.arrow_left,
                        size: 24.r,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.standardGap),
                  Center(
                    child: RadialGlow(
                      size: 480.r,
                      child: Image.asset(
                        AppAssets.forgotPasswordLogo,
                        width: 270.w,
                        height: 270.h,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.standardGap),
                  Text(
                    'Forgot Password?',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineLarge,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Don't worry! Enter the email or phone number linked to your account to receive a reset code.",
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.extraLargeGap),
                  CustomTextField(
                    label: 'Phone number or email',
                    hintText: 'name@example.com',
                    prefixIcon: IconsaxPlusLinear.sms,
                    controller: _identifierController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: AuthCubit.validateIdentifier,
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.status == AuthStatus.loading,
                    builder: (context, isLoading) {
                      return CustomPrimaryButton(
                        text: 'Send Reset Code',
                        isLoading: isLoading,
                        onPressed: _onSubmit,
                      );
                    },
                  ),
                  SizedBox(height: AppSpacing.extraLargeGap),
                  AuthFooterLink(
                    promptText: 'Remember your password? ',
                    actionText: 'Sign In',
                    onTap: () => context.go(Routes.signIn),
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
