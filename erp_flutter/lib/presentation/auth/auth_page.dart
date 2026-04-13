import 'package:erp_flutter/core/config/app_config.dart';
import 'package:erp_flutter/presentation/auth/auth_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, controller, _) {
        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: isWide
                          ? Row(
                              children: [
                                Expanded(child: _buildHeroPanel(context)),
                                const SizedBox(width: 24),
                                Expanded(
                                  child: _buildFormCard(context, controller),
                                ),
                              ],
                            )
                          : SingleChildScrollView(
                              child: Column(
                                children: [
                                  _buildHeroPanel(context),
                                  const SizedBox(height: 24),
                                  _buildFormCard(context, controller),
                                ],
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroPanel(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.storefront_rounded,
                size: 36,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'ERP Toko & Pengeluaran',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Satu aplikasi untuk stok barang, pencatatan pengeluaran, dan autentikasi multi-platform Android, iOS, dan Windows.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: const [
                _FeatureChip(
                  icon: Icons.inventory_2_outlined,
                  label: 'Kelola produk',
                ),
                _FeatureChip(
                  icon: Icons.receipt_long_outlined,
                  label: 'Catat pengeluaran',
                ),
                _FeatureChip(
                  icon: Icons.security_outlined,
                  label: 'JWT + Firebase',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard(BuildContext context, AuthController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: true,
                            label: Text('Login'),
                          ),
                          ButtonSegment<bool>(
                            value: false,
                            label: Text('Register'),
                          ),
                        ],
                        selected: {controller.isLoginMode},
                        onSelectionChanged: (selection) {
                          controller.toggleMode(selection.first);
                        },
                      ),
                      const SizedBox(height: 20),
                      if (!controller.isLoginMode) ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if (!controller.isLoginMode &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Nama wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!value.contains('@')) {
                            return 'Format email belum valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          if (value.length < 6) {
                            return 'Minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      if (!controller.isLoginMode) ...[
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Telepon',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (value) {
                            if (!controller.isLoginMode &&
                                (value == null || value.trim().isEmpty)) {
                              return 'Nomor telepon wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      FilledButton.icon(
                        onPressed: controller.isLoading
                            ? null
                            : () => _submit(controller),
                        icon: controller.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                controller.isLoginMode
                                    ? Icons.login
                                    : Icons.person_add_alt_1,
                              ),
                        label: Text(
                          controller.isLoading
                              ? 'Menghubungi server...'
                              : controller.isLoginMode
                              ? 'Login ke Backend'
                              : 'Register ke Backend',
                        ),
                      ),
                      if (controller.isLoading) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: controller.resetState,
                          icon: const Icon(Icons.cancel_outlined, size: 16),
                          label: const Text('Batalkan'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red.shade400,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _buildGoogleButton(controller),
                      const SizedBox(height: 16),
                      _buildPhoneSection(controller),
                      if (controller.error != null) ...[
                        const SizedBox(height: 16),
                        _MessageBanner(
                          color: Colors.red.shade50,
                          icon: Icons.error_outline,
                          textColor: Colors.red.shade900,
                          text: controller.error!,
                        ),
                      ],
                      if (controller.message != null) ...[
                        const SizedBox(height: 16),
                        _MessageBanner(
                          color: Colors.green.shade50,
                          icon: Icons.check_circle_outline,
                          textColor: Colors.green.shade900,
                          text: controller.message!,
                        ),
                      ],
                      if (controller.currentSession != null) ...[
                        const SizedBox(height: 16),
                        SelectableText(
                          'User: ${controller.currentSession!.user.email}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Kembalikan alasan tombol Google di-disable, atau null jika bisa diklik.
  String? _googleButtonReason(AuthController controller) {
    if (controller.isLoading) return null;

    // Platform tidak didukung
    if (!_supportsGoogleSignInOnThisPlatform()) {
      return 'Login Google belum tersedia di platform ini';
    }

    // Desktop Windows — butuh dart-define credentials
    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.windows &&
        !AppConfig.isGoogleOAuthConfigured) {
      return 'Google OAuth belum dikonfigurasi.\n'
          'Jalankan app via run.ps1 atau tambahkan\n'
          'GOOGLE_OAUTH_DESKTOP_CLIENT_ID &\n'
          'GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET\n'
          'ke erp-backend\\.env lalu restart app.';
    }

    // Firebase belum siap (platform non-Windows)
    if (!controller.isFirebaseReady &&
        (kIsWeb ||
            defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      return 'Google login menunggu Firebase siap';
    }

    return null; // tidak ada halangan — tombol aktif
  }

  Widget _buildGoogleButton(AuthController controller) {
    final reason = _googleButtonReason(controller);
    final isDisabled = controller.isLoading || reason != null;

    // Label dinamis berdasarkan kondisi
    String label;
    if (!_supportsGoogleSignInOnThisPlatform()) {
      label = 'Google login tidak tersedia di platform ini';
    } else if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.windows &&
        !AppConfig.isGoogleOAuthConfigured) {
      label = 'Google OAuth belum dikonfigurasi';
    } else if (!controller.isFirebaseReady) {
      label = 'Google login menunggu Firebase';
    } else {
      label = 'Login dengan Google';
    }

    final button = OutlinedButton.icon(
      onPressed: isDisabled ? null : controller.loginWithGoogle,
      icon: const Icon(Icons.g_mobiledata_rounded),
      label: Text(label),
    );

    if (reason == null || !isDisabled) return button;

    return Tooltip(
      message: reason,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 5),
      child: button,
    );
  }

  Widget _buildPhoneSection(AuthController controller) {
    return Column(
      children: [
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Nomor Telepon Firebase (+62...)',
            prefixIcon: Icon(Icons.sms_outlined),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: controller.isLoading || !controller.isFirebaseReady
                    ? null
                    : () => controller.requestPhoneOtp(
                        _phoneController.text.trim(),
                      ),
                child: const Text('Kirim OTP'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _otpController,
                decoration: const InputDecoration(labelText: 'Kode OTP'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: controller.isLoading || !controller.isFirebaseReady
                ? null
                : () => controller.verifyPhoneOtp(_otpController.text.trim()),
            child: Text(
              controller.isFirebaseReady
                  ? 'Verifikasi OTP'
                  : 'Phone Auth menunggu Firebase',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit(AuthController controller) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (controller.isLoginMode) {
      await controller.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      return;
    }

    await controller.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
    );
  }

  bool _supportsGoogleSignInOnThisPlatform() {
    if (kIsWeb) return true;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.windows;
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({
    required this.color,
    required this.icon,
    required this.textColor,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final Color textColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: textColor)),
          ),
        ],
      ),
    );
  }
}
