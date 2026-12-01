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
import 'package:car_house_app/features/auth/presentation/widgets/password_strength_indicator.dart';
import 'package:car_house_app/features/auth/presentation/widgets/password_visibility_button.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (context) => AuthCubit(
        sessionCubit: context.read<SessionCubit>(),
      ),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signUp(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final canPop = context.canPop();

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          context.go(Routes.completeProfile);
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
                          onPressed: () => context.pop(),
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
                  const AuthBrandHeader(heading: 'Create your account.'),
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
                        hintText: 'Create a password',
                        prefixIcon: IconsaxPlusLinear.lock,
                        obscureText: isObscured,
                        controller: _passwordController,
                        textInputAction: TextInputAction.done,
                        onChanged: (value) => context
                            .read<AuthCubit>()
                            .updatePasswordStrength(value),
                        validator: (value) =>
                            AuthCubit.validatePassword(value, isSignUp: true),
                        suffixIcon: PasswordVisibilityButton(
                          isObscured: isObscured,
                          onPressed: () => context
                              .read<AuthCubit>()
                              .togglePasswordVisibility(),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 12.h),
                  BlocSelector<AuthCubit, AuthState, PasswordStrength>(
                    selector: (state) => state.passwordStrength,
                    builder: (context, strength) {
                      return PasswordStrengthIndicator(strength: strength);
                    },
                  ),
                  SizedBox(height: AppSpacing.standardGap),
                  const _TermsAgreementRow(),
                  SizedBox(height: AppSpacing.largeGap),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (state) => state.status == AuthStatus.loading,
                    builder: (context, isLoading) {
                      return CustomPrimaryButton(
                        text: 'Create Account',
                        trailingIcon: IconsaxPlusLinear.user_add,
                        isLoading: isLoading,
                        onPressed: _onSubmit,
                      );
                    },
                  ),
                  SizedBox(height: AppSpacing.largeGap),
                  AuthFooterLink(
                    promptText: 'Already Have an Account? ',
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

class _TermsAgreementRow extends StatefulWidget {
  const _TermsAgreementRow();

  @override
  State<_TermsAgreementRow> createState() => _TermsAgreementRowState();
}

class _TermsAgreementRowState extends State<_TermsAgreementRow> {
  late final TapGestureRecognizer _termsTapRecognizer;
  late final TapGestureRecognizer _agreeTapRecognizer;

  @override
  void initState() {
    super.initState();
    _termsTapRecognizer = TapGestureRecognizer()..onTap = _openTerms;
    _agreeTapRecognizer = TapGestureRecognizer()..onTap = _toggleAgreement;
  }

  void _openTerms() {
    context.push(Routes.terms);
  }

  void _toggleAgreement() {
    context.read<AuthCubit>().toggleTermsAgreement();
  }

  @override
  void dispose() {
    _termsTapRecognizer.dispose();
    _agreeTapRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final agreed = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.agreedToTerms,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          SizedBox(
            width: 22.w,
            height: 22.h,
            child: Checkbox(
              value: agreed,
              onChanged: (value) =>
                  context.read<AuthCubit>().toggleTermsAgreement(value),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'I agree to the ',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
                recognizer: _agreeTapRecognizer,
                children: [
                  TextSpan(
                    text: 'Terms & Parking Regulations',
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.brandPrimary,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: palette.brandPrimary,
                    ),
                    recognizer: _termsTapRecognizer,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
