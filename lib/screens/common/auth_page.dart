import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/sound_service.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/providers/auth_provider.dart';
import '../../widgets/auth/auth_controls.dart';
import '../../widgets/auth/auth_shell.dart';
import '../../widgets/custom_text_field.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String _selectedRole = 'consumer';

  late final AnimationController _logoController;

  @override
  void initState() {
    super.initState();

    // floating animation for logo
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    Future.microtask(_loadRememberedUser);
  }

  Future<void> _loadRememberedUser() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.loadRememberedEmail();

    if (!mounted) return;

    setState(() {
      _rememberMe = authProvider.rememberMe;
      _emailController.text = authProvider.rememberedEmail;
    });
  }

  // navigate user based on role
  void _navigateByRole(String role) {
    if (!mounted) return;

    if (role == 'consumer') {
      Navigator.pushReplacementNamed(context, AppRoutes.consumerNav);
    } else if (role == 'provider') {
      Navigator.pushReplacementNamed(context, AppRoutes.providerDashboard);
    } else if (role == 'admin') {
      Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    final authProvider = context.read<AuthProvider>();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    // register validation
    if (!_isLogin && name.isEmpty) {
      _showMessage('Please enter your name');
      return;
    }

    // empty fields validation
    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please enter email and password');
      return;
    }

    // email validation
    if (!email.contains('@')) {
      _showMessage('Please enter a valid email');
      return;
    }

    // password validation
    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters');
      return;
    }

    bool success = false;

    // login flow
    if (_isLogin) {
      success = await authProvider.login(
        email: email,
        password: password,
        rememberMe: _rememberMe,
      );

      if (!mounted) return;

      if (success && authProvider.currentUser != null) {
        await SoundService.play('success.mp3');

        if (!mounted) return;

        _navigateByRole(authProvider.currentUser!.role);
      }
    }

    // register flow
    else {
      success = await authProvider.register(
        name: name,
        email: email,
        password: password,
        role: _selectedRole,
      );

      if (!mounted) return;

      if (success) {
        await SoundService.play('success.mp3');

        if (!mounted) return;

        _showMessage('Account created successfully. Please sign in.');

        setState(() {
          _isLogin = true;
          _selectedRole = 'consumer';
          _passwordController.clear();
          _obscurePassword = true;
        });
      }
    }

    // show auth error message
    if (!mounted) return;

    if (!success && authProvider.errorMessage != null) {
      _showMessage(authProvider.errorMessage!);
    }
  }

  // google login
  Future<void> _loginWithGoogle() async {
    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.loginWithGoogle();

    if (!mounted) return;

    if (success && authProvider.currentUser != null) {
      _navigateByRole(authProvider.currentUser!.role);
    } else if (authProvider.errorMessage != null) {
      _showMessage(authProvider.errorMessage!);
    }
  }

  // forgot password dialog
  Future<void> _showForgotPasswordDialog() async {
    final authProvider = context.read<AuthProvider>();

    final emailController = TextEditingController(
      text: _emailController.text,
    );

    final newPasswordController = TextEditingController();

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFCFFFC),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          title: const Text(
            'Reset Password',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w900,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: emailController,
                labelText: 'Email',
                hintText: 'example@mail.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              CustomTextField(
                controller: newPasswordController,
                labelText: 'New Password',
                hintText: 'At least 6 characters',
                prefixIcon: Icons.lock_reset_outlined,
                obscureText: true,
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                FocusScope.of(dialogContext).unfocus();

                final email = emailController.text.trim();
                final newPassword = newPasswordController.text.trim();

                // reset validation
                if (email.isEmpty || newPassword.isEmpty) {
                  _showMessage('Please enter email and new password');
                  return;
                }

                if (!email.contains('@')) {
                  _showMessage('Please enter a valid email');
                  return;
                }

                if (newPassword.length < 6) {
                  _showMessage('Password must be at least 6 characters');
                  return;
                }

                final success = await authProvider.resetPassword(
                  email: email,
                  newPassword: newPassword,
                );

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext);

                if (!mounted) return;

                if (success) {
                  await SoundService.play('notification.mp3');

                  if (!mounted) return;

                  _showMessage('Password updated successfully.');
                } else {
                  _showMessage(
                    authProvider.errorMessage ?? 'Failed to update password',
                  );
                }
              },
              child: const Text(
                'Update',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        );
      },
    );

    emailController.dispose();
    newPasswordController.dispose();
  }

  // switch between login and register
  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _selectedRole = 'consumer';
      _passwordController.clear();
      _obscurePassword = true;
    });
  }

  // reusable snackbar message
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();

    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return AuthShell(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 24),

          // animated logo section
          Transform.translate(
            offset: const Offset(0, -6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.88, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutBack,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: child,
                );
              },
              child: AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  final floatY = -3 + (6 * _logoController.value);

                  return Transform.translate(
                    offset: Offset(0, floatY),
                    child: child,
                  );
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: 22,
                          sigmaY: 22,
                        ),
                        child: Opacity(
                          opacity: 0.34,
                          child: Image.asset(
                            'assets/images/relooplogover1.PNG',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 145,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ecoLime.withValues(alpha: 0.11),
                            blurRadius: 33,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/relooplogover1.PNG',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            'FRESH DEALS. LESS WASTE.',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.64),
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.15,
            ),
          ),

          const SizedBox(height: 18),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Container(
              key: ValueKey(_isLogin),
              constraints: const BoxConstraints(maxWidth: 430),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FBF7),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.26),
                    blurRadius: 34,
                    offset: const Offset(0, 18),
                  ),
                  BoxShadow(
                    color: AppColors.ecoLime.withValues(alpha: 0.08),
                    blurRadius: 38,
                    spreadRadius: -4,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Column(
                  children: [
                    // auth card header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.ecoLime.withValues(alpha: 0.52),
                            AppColors.primarySoft.withValues(alpha: 0.95),
                            const Color(0xFFFCFFFC),
                          ],
                          stops: const [0.0, 0.68, 1.0],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 46,
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppColors.primaryDeep.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const SizedBox(height: 17),
                          Text(
                            _isLogin ? 'Log in' : 'Sign up',
                            style: const TextStyle(
                              color: AppColors.primaryDeep,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isLogin
                                ? 'Welcome back to fresh deals.'
                                : 'Create your ReLoop account.',
                            style: TextStyle(
                              color: AppColors.primaryDeep.withValues(
                                alpha: 0.70,
                              ),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                      child: Column(
                        children: [
                          // register only name field
                          if (!_isLogin) ...[
                            CustomTextField(
                              controller: _nameController,
                              labelText: 'Name',
                              hintText: 'Your full name',
                              prefixIcon: Icons.person_outline,
                            ),
                            const SizedBox(height: 9),
                          ],

                          CustomTextField(
                            controller: _emailController,
                            labelText: 'Email',
                            hintText: 'example@mail.com',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 9),

                          // password field with show/hide button
                          CustomTextField(
                            controller: _passwordController,
                            labelText: 'Password',
                            hintText: 'Enter password',
                            prefixIcon: Icons.lock_outline,
                            obscureText: _obscurePassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.textMedium,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),

                          // login only section
                          if (_isLogin) ...[
                            const SizedBox(height: 8),
                            RememberForgotRow(
                              value: _rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              onForgot: _showForgotPasswordDialog,
                            ),
                          ],

                          // register only role selection
                          if (!_isLogin) ...[
                            const SizedBox(height: 7),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'At least 6 characters',
                                style: TextStyle(
                                  color: AppColors.textMedium.withValues(
                                    alpha: 0.72,
                                  ),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: RoleOption(
                                    title: 'Consumer',
                                    icon: Icons.shopping_bag_outlined,
                                    selected: _selectedRole == 'consumer',
                                    onTap: () {
                                      setState(() {
                                        _selectedRole = 'consumer';
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: RoleOption(
                                    title: 'Provider',
                                    icon: Icons.storefront_outlined,
                                    selected: _selectedRole == 'provider',
                                    onTap: () {
                                      setState(() {
                                        _selectedRole = 'provider';
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 16),

                          // loading state while auth request is running
                          authProvider.isLoading
                              ? const LoadingButton()
                              : PrimaryButton(
                            text: _isLogin ? 'Log in' : 'Sign up',
                            onTap: _submit,
                          ),

                          const SizedBox(height: 12),

                          const DividerText(text: 'OR'),

                          const SizedBox(height: 12),

                          GoogleButton(
                            onTap: _loginWithGoogle,
                          ),

                          const SizedBox(height: 12),

                          // switch between login and register mode
                          GestureDetector(
                            onTap: _toggleMode,
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                              ),
                              child: Text(
                                _isLogin
                                    ? "Don't have an account? Register here!"
                                    : "Already have an account? Log in here!",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Helping reduce food waste across Istanbul',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.66),
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}