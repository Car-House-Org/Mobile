import 'package:car_house_app/core/routing/routes.dart';
import 'package:car_house_app/core/session/session_cubit.dart';
import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:car_house_app/core/theme/app_spacing.dart';
import 'package:car_house_app/core/widgets/custom_primary_button.dart';
import 'package:car_house_app/core/widgets/custom_text_field.dart';
import 'package:car_house_app/features/auth/logic/auth_cubit.dart';
import 'package:car_house_app/features/auth/logic/auth_state.dart';
import 'package:car_house_app/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:car_house_app/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:car_house_app/features/auth/presentation/widgets/auth_language_button.dart';
import 'package:car_house_app/features/auth/presentation/widgets/password_visibility_button.dart';
import 'package:car_house_app/features/auth/presentation/widgets/social_auth_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (context) => AuthCubit(
        sessionCubit: context.read<SessionCubit>(),
      ),
      child: const _SignInView(),
    );
  }
}

class _SignInView extends StatefulWidget {
  const _SignInView();

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onContinueAsGuest() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.home);
    }
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final canPop = context.canPop();

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          final user = state.authenticatedUser;
          if (user != null && !user.isProfileComplete) {
            context.go(Routes.completeProfile);
          } else {
            context.go(Routes.home);
          }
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
              vertical: AppSpacing.standardGap,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (canPop)
                        IconButton(
                          onPressed: _onContinueAsGuest,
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
                        )
                      else
                        const SizedBox.shrink(),
                      const AuthLanguageButton(),
                    ],
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  const AuthBrandHeader(
                    heading: 'Welcome Back.',
                    logoSubtitle: 'Park faster, Save time.',
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  CustomTextField(
                    label: 'Email Address',
                    hintText: 'name@example.com',
                    prefixIcon: IconsaxPlusLinear.sms,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: AuthCubit.validateEmail,
                  ),
                  SizedBox(height: AppSpacing.standardGap),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.isPasswordObscured,
                    builder: (context, isObscured) {
                      return CustomTextField(
                        label: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: IconsaxPlusLinear.lock,
                        obscureText: isObscured,
                        controller: _passwordController,
                        textInputAction: TextInputAction.done,
                        validator: AuthCubit.validatePassword,
                        suffixIcon: PasswordVisibilityButton(
                          isObscured: isObscured,
                          onPressed: () => context
                              .read<AuthCubit>()
                              .togglePasswordVisibility(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => context.push(Routes.forgotPassword),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 4.h,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: textTheme.labelMedium?.copyWith(
                          color: palette.brandPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.status == AuthStatus.loading,
                    builder: (context, isLoading) {
                      return CustomPrimaryButton(
                        text: 'Sign In',
                        trailingIcon: IconsaxPlusLinear.login,
                        isLoading: isLoading,
                        onPressed: _onSubmit,
                      );
                    },
                  ),
                  SizedBox(height: 10.h),
                  Center(
                    child: TextButton(
                      onPressed: _onContinueAsGuest,
                      child: Text(
                        'Continue as Guest',
                        style: textTheme.labelMedium?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.smallGap),
                  SocialAuthSection(
                    onGooglePressed: () {},
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  AuthFooterLink(
                    promptText: "Don't Have Account? ",
                    actionText: 'Sign Up',
                    onTap: () => context.go(Routes.signUp),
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
