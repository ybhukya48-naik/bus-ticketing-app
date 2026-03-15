import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/app_session.dart';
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -90,
              left: -60,
              child: _BlurBubble(
                size: 220,
                colors: const [Color(0x221F8A70), Color(0x140F6B4D)],
              ),
            ),
            Positioned(
              bottom: -120,
              right: -80,
              child: _BlurBubble(
                size: 260,
                colors: const [Color(0x22D6A419), Color(0x121F8A70)],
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
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Color(0x1A1F2A37),
                                      blurRadius: 24,
                                      offset: Offset(0, 10)),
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
                                              fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 6),
                                  const Text(
                                      'Sign in to continue booking your trips',
                                      style:
                                          TextStyle(color: Color(0xFF6A7485))),
                                  const SizedBox(height: 24),
                                  _buildModeSelector(),
                                  const SizedBox(height: 16),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 260),
                                    switchInCurve: Curves.easeOut,
                                    switchOutCurve: Curves.easeIn,
                                    child: _buildModeContent(authProvider),
                                  ),
                                  if (_message != null) ...[
                                    const SizedBox(height: 12),
                                    Text(_message!,
                                        style: const TextStyle(
                                            color: Color(0xFF374151))),
                                  ],
                                  if (authProvider.error != null) ...[
                                    const SizedBox(height: 8),
                                    Text(authProvider.error!,
                                        style:
                                            const TextStyle(color: Colors.red)),
                                  ],
                                  const SizedBox(height: 20),
                                  const Center(
                                    child: Text(
                                      'Terms and Privacy Policy',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF8B93A3)),
                                    ),
                                  ),
                                ],
                              ),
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
    );
  }

  Widget _buildModeSelector() {
    final items = const [
      (mode: 0, label: 'Mobile OTP', icon: Icons.sms_outlined),
      (mode: 1, label: 'Password', icon: Icons.lock_outline),
      (mode: 2, label: 'Google', icon: Icons.account_circle_outlined),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items.map((item) {
              final selected = _mode == item.mode;
              final width = compact
                  ? (constraints.maxWidth - 14) / 2
                  : (constraints.maxWidth - 20) / 3;
              return SizedBox(
                width: width,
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
      },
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
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          if (_otpSent) ...[
            const SizedBox(height: 12),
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
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _GradientButton(
            text: authProvider.loading ? 'Please wait...' : 'Send OTP',
            onTap: authProvider.loading ? null : _sendOtp,
          ),
          if (_otpSent) ...[
            const SizedBox(height: 10),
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
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          _GradientButton(
            text: authProvider.loading ? 'Please wait...' : 'Login',
            onTap: authProvider.loading ? null : _loginWithPassword,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Forgot password flow can be added here.')),
                );
              },
              child: const Text('Forgot Password'),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Create account',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _signupNameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              labelText: 'Username',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _signupPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Signup Password',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _signupPhoneController,
            decoration: InputDecoration(
              labelText: 'Mobile Number *',
              filled: true,
              fillColor: const Color(0xFFF8FAFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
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
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 16,
                  color: selected
                      ? AppColors.primaryGreen
                      : const Color(0xFF5C667A)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? const Color(0xFF1E293B)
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
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: disabled
              ? const LinearGradient(
                  colors: [Color(0xFFBDBDBD), Color(0xFFBDBDBD)])
              : const LinearGradient(
                  colors: [AppColors.primaryGreen, AppColors.highlightTeal]),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(
                text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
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
      borderRadius: BorderRadius.circular(14),
      elevation: 1,
      shadowColor: const Color(0x22000000),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E7F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 26,
                height: 26,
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
                    fontSize: 15,
                    color: Color(0xFF4285F4),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                loading ? 'Please wait...' : 'Continue with Google',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlurBubble extends StatelessWidget {
  final double size;
  final List<Color> colors;

  const _BlurBubble({required this.size, required this.colors});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
      ),
    );
  }
}
