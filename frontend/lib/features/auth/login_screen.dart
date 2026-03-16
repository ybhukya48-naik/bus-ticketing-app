import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
import '../../core/widgets/app_notification.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _signupPhoneController = TextEditingController();
  String? _message;
  int _mode = 1;
  bool _otpSent = false;
  bool _cardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _cardVisible = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -60,
                right: -40,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(10),
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -60,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(8),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight - 36),
                      child: Center(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 350),
                          opacity: _cardVisible ? 1 : 0,
                          child: AnimatedSlide(
                            duration: const Duration(milliseconds: 350),
                            offset: _cardVisible
                                ? Offset.zero
                                : const Offset(0, 0.05),
                            curve: Curves.easeOutCubic,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 430),
                              child: Column(
                                children: [
                                  // Logo at top
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withAlpha(30),
                                          blurRadius: 20,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Container(
                                      margin: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppColors.goldGradient,
                                      ),
                                      child: const Icon(Icons.directions_bus_filled_rounded,
                                          color: Colors.white, size: 24),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text('Transitra',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: 1)),
                                  const SizedBox(height: 18),
                                  // Card
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                            color: Colors.black.withAlpha(40),
                                            blurRadius: 30,
                                            offset: const Offset(0, 12)),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Welcome Back',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall
                                                ?.copyWith(
                                                    fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 4),
                                        const Text(
                                            'Sign in to continue booking your trips',
                                            style: TextStyle(
                                                color: Color(0xFF6A7485), fontSize: 13)),
                                        const SizedBox(height: 16),
                                        _buildModeSelector(),
                                        const SizedBox(height: 12),
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 260),
                                          switchInCurve: Curves.easeOut,
                                          switchOutCurve: Curves.easeIn,
                                          child: _buildModeContent(authProvider),
                                        ),
                                        if (_message != null) ...[
                                          const SizedBox(height: 8),
                                          Text(_message!,
                                              style: const TextStyle(
                                                  color: Color(0xFF374151), fontSize: 12)),
                                        ],
                                        if (authProvider.error != null) ...[
                                          const SizedBox(height: 6),
                                          Text(authProvider.error!,
                                              style: const TextStyle(
                                                  color: Colors.red, fontSize: 12)),
                                        ],
                                        const SizedBox(height: 14),
                                        const Center(
                                          child: Text(
                                            'Terms and Privacy Policy',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFF8B93A3)),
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
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeSelector() {
    final items = const [
      (mode: 0, label: 'OTP', icon: Icons.sms_outlined),
      (mode: 1, label: 'Password', icon: Icons.lock_outline),
      (mode: 2, label: 'Google', icon: Icons.account_circle_outlined),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: items.map((item) {
          final selected = _mode == item.mode;
          return Expanded(
            child: _ModePill(
              label: item.label,
              icon: item.icon,
              selected: selected,
              onTap: () => setState(() => _mode = item.mode),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildModeContent(AuthProvider authProvider) {
    if (_mode == 0) {
      return Column(
        key: const ValueKey('otp'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _phoneController,
            decoration: InputDecoration(
              labelText: 'Phone number',
              hintText: '+91 9876543210',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          if (_otpSent) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'OTP verification',
                hintText: 'Enter 6-digit OTP',
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF8FAFF),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _GradientButton(
            text: authProvider.loading ? 'Please wait...' : 'Send OTP',
            onTap: authProvider.loading ? null : _sendOtp,
          ),
          if (_otpSent) ...[
            const SizedBox(height: 8),
            _GradientButton(
              text: 'Login with OTP',
              onTap: authProvider.loading ? null : _verifyOtp,
            ),
          ],
        ],
      );
    }

    if (_mode == 1) {
      return Column(
        key: const ValueKey('password'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _identifierController,
            decoration: InputDecoration(
              labelText: 'Email or Username',
              hintText: 'name@mail.com or umamahesh',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          _GradientButton(
            text: authProvider.loading ? 'Please wait...' : 'Login',
            onTap: authProvider.loading ? null : _loginWithPassword,
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                AppNotification.show(context,
                    message: 'Forgot password flow can be added here.',
                    type: NotificationType.info);
              },
              child: const Text('Forgot Password', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Create account',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: _signupNameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'Username',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _signupPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Signup Password',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _signupPhoneController,
            decoration: InputDecoration(
              labelText: 'Mobile Number *',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: authProvider.loading ? null : _registerWithPassword,
            child: const Text('Create Account'),
          ),
        ],
      );
    }

    return Column(
      key: const ValueKey('google'),
      children: [
        _GoogleButton(
          loading: authProvider.loading,
          onTap: authProvider.loading ? null : _loginWithGoogle,
        ),
      ],
    );
  }

  Future<void> _sendOtp() async {
    _message = null;
    await context.read<AuthProvider>().sendOtp(_phoneController.text.trim());
    setState(() {
      _otpSent = true;
      _message = 'OTP sent to your mobile number. Valid for 2 minutes.';
    });
  }

  Future<void> _verifyOtp() async {
    final ok = await context
        .read<AuthProvider>()
        .verifyOtp(_phoneController.text.trim(), _otpController.text.trim());
    if (!mounted) {
      return;
    }
    if (ok) {
      _onAuthSuccess();
    } else {
      setState(() {
        _message = 'OTP verification failed.';
      });
    }
  }

  Future<void> _loginWithPassword() async {
    final ok = await context.read<AuthProvider>().loginWithPassword(
          identifier: _identifierController.text.trim(),
          password: _passwordController.text,
        );
    if (!mounted) {
      return;
    }
    if (ok) {
      _onAuthSuccess();
    }
  }

  Future<void> _registerWithPassword() async {
    if (_signupNameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _signupPhoneController.text.trim().isEmpty) {
      setState(() {
        _message = 'Name, email and mobile number are required for signup.';
      });
      return;
    }

    final phone = _signupPhoneController.text.trim();
    final validPhone = RegExp(r'^\+?[0-9]{10,15}$').hasMatch(phone);
    if (!validPhone) {
      setState(() {
        _message = 'Enter a valid mobile number.';
      });
      return;
    }

    final ok = await context.read<AuthProvider>().registerWithPassword(
          username: _usernameController.text.trim(),
          name: _signupNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _signupPasswordController.text,
          phone: phone,
        );
    if (!mounted) {
      return;
    }
    if (ok) {
      _onAuthSuccess();
    }
  }

  Future<void> _loginWithGoogle() async {
    final ok = await context.read<AuthProvider>().loginWithGoogle();
    if (!mounted) {
      return;
    }
    if (ok) {
      _onAuthSuccess();
    }
  }

  void _onAuthSuccess() {
    if (!mounted) {
      return;
    }
    final pendingRoute = AppSession.pendingRouteAfterLogin;
    AppSession.pendingRouteAfterLogin = null;

    if (Navigator.of(context).canPop()) {
      context.pop(true);
      return;
    }

    if (pendingRoute != null && pendingRoute.isNotEmpty) {
      context.go(pendingRoute);
      return;
    }
    context.go('/home');
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black.withAlpha(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 14,
                  color: selected
                      ? AppColors.primaryNavy
                      : const Color(0xFF5C667A)),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: selected
                        ? AppColors.primaryNavy
                        : const Color(0xFF3F4B63),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const _GradientButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: disabled
              ? const LinearGradient(
                  colors: [Color(0xFFBDBDBD), Color(0xFFBDBDBD)])
              : AppColors.brandGradient,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onTap;

  const _GoogleButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      elevation: 1,
      shadowColor: const Color(0x22000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E7F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFD6DBE6)),
                ),
                child: const Text(
                  'G',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF4285F4),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                loading ? 'Please wait...' : 'Continue with Google',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
