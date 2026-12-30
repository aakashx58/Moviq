import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/brand_button.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_layout.dart';
import '../widgets/social_auth_buttons.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  void _fillDemo() {
    _emailController.text = AppConstants.demoEmail;
    _passwordController.text = AppConstants.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          context.go(Routes.shell);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        final errorMessage = state is AuthError ? state.message : null;

        return AuthLayout(
          title: 'Welcome back',
          subtitle: 'Sign in to keep everything moving with Moviq.',
          footer: AuthSwitchPrompt(
            prompt: 'New to Moviq?',
            actionLabel: 'Create account',
            onTap: () => context.go(Routes.register),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorMessage != null) ...[
                  AuthErrorBanner(message: errorMessage),
                  SizedBox(height: context.h(16)),
                ],
                AppTextField(
                  controller: _emailController,
                  label: 'Email address',
                  hint: 'you@example.com',
                  prefixIcon: AppIcons.mail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
                SizedBox(height: context.h(16)),
                AppTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: AppIcons.lock,
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.password,
                  onFieldSubmitted: (_) => _submit(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Password reset link sent to your email.',
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(12.5),
                        fontWeight: AppFontWeights.semiBold,
                        color: c.brand,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: context.h(8)),
                BrandButton(
                  label: 'Log In',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
                SizedBox(height: context.h(20)),
                const SocialAuthButtons(),
                SizedBox(height: context.h(20)),
                BrandButton(
                  label: 'Explore as guest',
                  variant: BrandButtonVariant.surface,
                  icon: AppIcons.exploreOutline,
                  onPressed: isLoading
                      ? null
                      : () => context.read<AuthCubit>().continueAsGuest(),
                ),
                SizedBox(height: context.h(20)),
                _DemoAccountCard(onTap: _fillDemo),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DemoAccountCard extends StatelessWidget {
  const _DemoAccountCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.sp(18)),
        child: Container(
          padding: EdgeInsets.all(context.sp(14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(18)),
            border: Border.all(color: c.outline),
          ),
          child: Row(
            children: [
              Container(
                width: context.w(36),
                height: context.h(36),
                decoration: BoxDecoration(
                  color: c.brandSoft,
                  borderRadius: BorderRadius.circular(context.sp(12)),
                ),
                child: Icon(AppIcons.bolt, size: context.sp(18), color: c.brand),
              ),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo account',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(12.5),
                        fontWeight: AppFontWeights.semiBold,
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.h(2)),
                    Text(
                      '${AppConstants.demoEmail} · ${AppConstants.demoPassword}',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(11.5),
                        fontWeight: AppFontWeights.medium,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.w(8)),
              Text(
                'Autofill',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(12),
                  fontWeight: AppFontWeights.semiBold,
                  color: c.brand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
