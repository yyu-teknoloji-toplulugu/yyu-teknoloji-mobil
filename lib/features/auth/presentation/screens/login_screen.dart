// ============================================================================
// DOSYA: lib/features/auth/presentation/screens/login_screen.dart
// GÖREV: Issue #7 — Login (Giriş Yap) Ekranı
// TASARIM REFERANSI: docs/design/CORE-SCREENS.md Bölüm 4 & 6
// ============================================================================
//
// ÖĞRENME NOTU (Bu Ekranda Neler Var?):
// 1. `GlobalKey<FormState>` ile tüm kutuların doğrulamasını (`validate()`) tek seferde yaparız.
// 2. `FocusNode` ile doğrulama hatası olduğunda İLK hatalı alana otomatik odaklanırız
//    (CORE-SCREENS.md Bölüm 6 Durum Matrisi kuralı).
// 3. `_obscurePassword` değişkeni parola kutusundaki göz ikonuna basıldığında
//    `setState` ile şifreyi gösterip gizler.
// 4. Sunucu hatası varsa form kartının hemen üstünde `AuthStatusBanner` açılır.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/auth_validators.dart';
import '../providers/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  @override
  void dispose() {
    // Ekran bellekten silinirken controller ve focusNode'ları kapatmak zorunludur.
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  /// Doğrulama başarısız olduğunda ilk hatalı alanı bulup imleci oraya odaklar.
  void _focusFirstInvalidField() {
    if (AuthValidators.email(_emailController.text) != null) {
      _emailFocusNode.requestFocus();
    } else if (AuthValidators.loginPassword(_passwordController.text) != null) {
      _passwordFocusNode.requestFocus();
    }
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    // Formdaki tüm `validator` kurallarını çalıştır; hata varsa ilk hatalı alana odaklan ve dur!
    if (!_formKey.currentState!.validate()) {
      _focusFirstInvalidField();
      return;
    }

    final success = await ref
        .read(authControllerProvider.notifier)
        .login(
          email: _emailController.text,
          password: _passwordController.text,
        );

    if (success && mounted) {
      context.go(RouteNames.home);
    }
  }

  void _goToRegister() {
    ref.read(authControllerProvider.notifier).clearError();
    context.go(RouteNames.register);
  }

  void _showForgotPasswordNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Parola sıfırlama bağlantısı için topluluk yönetimiyle iletişime geçebilir veya yakında eklenecek e-posta sıfırlama adımını kullanabilirsiniz.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      backgroundColor: AuthPalette.gray50,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Üst Kurumsal Marka Şeridi
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: BrandWordmark.authLight(),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 2. Başlık ve Alt Açıklama
                    const Text(
                      'Tekrar Hoş Geldin',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AuthPalette.navy900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Topluluk hesabına giriş yap ve etkinlikleri takip etmeye devam et.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AuthPalette.gray600,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Koşullu Güvenli Hata Banner'ı (Yalnızca API hatası olduğunda görünür)
                    if (authState.errorMessage != null) ...[
                      AuthStatusBanner(
                        key: const Key('login_error_banner'),
                        message: authState.errorMessage!,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // 4. Beyaz Form Kartı (#FFFFFF, radius 16px, 1px #DCE3EE, padding 20px)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AuthPalette.white,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                        border: Border.all(color: AuthPalette.gray200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthLabeledTextField(
                            fieldKey: const Key('login_email_field'),
                            label: 'E-posta Adresi',
                            hintText: 'ornek@yyu.edu.tr',
                            controller: _emailController,
                            focusNode: _emailFocusNode,
                            prefixIcon: Icons.alternate_email_rounded,
                            enabled: !authState.isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: AuthValidators.email,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AuthLabeledTextField(
                            fieldKey: const Key('login_password_field'),
                            label: 'Parola',
                            hintText: '••••••••',
                            controller: _passwordController,
                            focusNode: _passwordFocusNode,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            enabled: !authState.isLoading,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onFieldSubmitted: (_) => _handleLogin(),
                            validator: AuthValidators.loginPassword,
                            suffixIcon: IconButton(
                              key: const Key('login_toggle_password'),
                              tooltip: _obscurePassword
                                  ? 'Parolayı göster'
                                  : 'Parolayı gizle',
                              onPressed: authState.isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: AuthPalette.gray400,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const Key('login_forgot_password_button'),
                              onPressed: authState.isLoading
                                  ? null
                                  : _showForgotPasswordNotice,
                              style: TextButton.styleFrom(
                                foregroundColor: AuthPalette.electric600,
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Şifremi Unuttum?'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AuthPrimaryButton(
                            buttonKey: const Key('login_submit_button'),
                            label: 'Giriş Yap',
                            isLoading: authState.isLoading,
                            onPressed: _handleLogin,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 5. Alt Kayıt Yönlendirme Satırı (Wrap: dar ekranlarda taşmayı önler)
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Hesabın yok mu?',
                          style: TextStyle(
                            fontSize: 14,
                            color: AuthPalette.gray600,
                          ),
                        ),
                        TextButton(
                          key: const Key('login_go_to_register_button'),
                          onPressed: authState.isLoading ? null : _goToRegister,
                          style: TextButton.styleFrom(
                            foregroundColor: AuthPalette.electric600,
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Kayıt Ol'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
