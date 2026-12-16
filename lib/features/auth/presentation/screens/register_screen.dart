// ============================================================================
// DOSYA: lib/features/auth/presentation/screens/register_screen.dart
// GÖREV: Issue #7 — Register (Kayıt Ol) Ekranı
// TASARIM REFERANSI: docs/design/CORE-SCREENS.md Bölüm 5 & 6
// ============================================================================
//
// ÖĞRENME NOTU (Kayıt Ekranının Giriş Ekranından Farkları):
// 1. Ad Soyad, E-posta, Bölüm/Fakülte (opsiyonel), Parola ve Parola Tekrar
//    olmak üzere 5 alan içerir ve hata durumunda ilk hatalı alana odaklanır.
// 2. Parola alanına her harf yazıldığında (`onChanged`) `PasswordStrengthBar`
//    canlı olarak güncellenir (Zayıf / Orta güçte / Güçlü şifre).
// 3. KVKK ve topluluk üyelik kuralları onay kutusu (`_acceptedTerms`) işaretlenmeden
//    kayıt isteği gönderilmez ve kırmızı uyarı gösterilir.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/auth_validators.dart';
import '../providers/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _departmentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _fullNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _departmentFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  PasswordStrength _passwordStrength = PasswordStrength.empty;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _departmentController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameFocus.dispose();
    _emailFocus.dispose();
    _departmentFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  /// CORE-SCREENS.md Bölüm 6: Doğrulama hatasında ilk hatalı alana odaklanılır.
  void _focusFirstInvalidField() {
    if (AuthValidators.fullName(_fullNameController.text) != null) {
      _fullNameFocus.requestFocus();
    } else if (AuthValidators.email(_emailController.text) != null) {
      _emailFocus.requestFocus();
    } else if (AuthValidators.department(_departmentController.text) != null) {
      _departmentFocus.requestFocus();
    } else if (AuthValidators.registerPassword(_passwordController.text) !=
        null) {
      _passwordFocus.requestFocus();
    } else if (AuthValidators.confirmPassword(
          _confirmPasswordController.text,
          _passwordController.text,
        ) !=
        null) {
      _confirmFocus.requestFocus();
    }
  }

  void _goToLogin() {
    ref.read(authControllerProvider.notifier).clearError();
    context.go(RouteNames.login);
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState!.validate();
    setState(() {
      _showTermsError = !_acceptedTerms;
    });

    if (!isFormValid) {
      _focusFirstInvalidField();
      return;
    }
    if (!_acceptedTerms) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _fullNameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          department: _departmentController.text,
        );

    if (success && mounted) {
      context.go(RouteNames.home);
    }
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Geri Butonu (44x44) + Kompakt Marka Şeridi
                    Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: IconButton(
                            key: const Key('register_back_button'),
                            tooltip: 'Giriş ekranına dön',
                            onPressed: authState.isLoading ? null : _goToLogin,
                            style: IconButton.styleFrom(
                              backgroundColor: AuthPalette.white,
                              side: const BorderSide(
                                color: AuthPalette.gray200,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                              color: AuthPalette.navy900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(child: BrandWordmark.authLight()),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 2. Başlık ve Alt Açıklama
                    const Text(
                      'Aramıza Katıl',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AuthPalette.navy900,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Etkinliklere katıl, QR biletini al ve topluluk duyurularını kaçırma.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AuthPalette.gray600,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Koşullu Güvenli Hata Banner'ı
                    if (authState.errorMessage != null) ...[
                      AuthStatusBanner(
                        key: const Key('register_error_banner'),
                        message: authState.errorMessage!,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // 4. Beyaz Form Kartı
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
                            fieldKey: const Key('register_name_field'),
                            label: 'Ad Soyad',
                            hintText: 'Adınız Soyadınız',
                            controller: _fullNameController,
                            focusNode: _fullNameFocus,
                            prefixIcon: Icons.person_outline_rounded,
                            enabled: !authState.isLoading,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            validator: AuthValidators.fullName,
                          ),
                          const SizedBox(height: 14),
                          AuthLabeledTextField(
                            fieldKey: const Key('register_email_field'),
                            label: 'E-posta Adresi',
                            hintText: 'ad.soyad@yyu.edu.tr',
                            controller: _emailController,
                            focusNode: _emailFocus,
                            prefixIcon: Icons.alternate_email_rounded,
                            enabled: !authState.isLoading,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: AuthValidators.email,
                          ),
                          const SizedBox(height: 14),
                          AuthLabeledTextField(
                            fieldKey: const Key('register_department_field'),
                            label: 'Bölüm / Fakülte (Opsiyonel)',
                            hintText: 'Bilgisayar Mühendisliği',
                            controller: _departmentController,
                            focusNode: _departmentFocus,
                            prefixIcon: Icons.school_outlined,
                            enabled: !authState.isLoading,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            validator: AuthValidators.department,
                          ),
                          const SizedBox(height: 14),
                          AuthLabeledTextField(
                            fieldKey: const Key('register_password_field'),
                            label: 'Parola',
                            hintText: 'En az 8 karakter',
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            enabled: !authState.isLoading,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: AuthValidators.registerPassword,
                            onChanged: (value) {
                              setState(() {
                                _passwordStrength =
                                    AuthValidators.evaluatePasswordStrength(
                                      value,
                                    );
                              });
                            },
                            suffixIcon: IconButton(
                              key: const Key('register_toggle_password'),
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
                          PasswordStrengthBar(strength: _passwordStrength),
                          const SizedBox(height: 14),
                          AuthLabeledTextField(
                            fieldKey: const Key('register_confirm_field'),
                            label: 'Parola Tekrar',
                            hintText: 'Parolayı tekrar girin',
                            controller: _confirmPasswordController,
                            focusNode: _confirmFocus,
                            prefixIcon: Icons.lock_reset_rounded,
                            obscureText: _obscureConfirmPassword,
                            enabled: !authState.isLoading,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _handleRegister(),
                            validator: (value) =>
                                AuthValidators.confirmPassword(
                                  value,
                                  _passwordController.text,
                                ),
                            suffixIcon: IconButton(
                              key: const Key('register_toggle_confirm'),
                              tooltip: _obscureConfirmPassword
                                  ? 'Parolayı göster'
                                  : 'Parolayı gizle',
                              onPressed: authState.isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _obscureConfirmPassword =
                                            !_obscureConfirmPassword;
                                      });
                                    },
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                                color: AuthPalette.gray400,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // KVKK ve Topluluk Üyelik Kuralları Onay Kutusu
                          InkWell(
                            key: const Key('register_terms_checkbox'),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusSm,
                            ),
                            onTap: authState.isLoading
                                ? null
                                : () {
                                    setState(() {
                                      _acceptedTerms = !_acceptedTerms;
                                      if (_acceptedTerms) {
                                        _showTermsError = false;
                                      }
                                    });
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: Checkbox(
                                      value: _acceptedTerms,
                                      activeColor: AuthPalette.electric600,
                                      onChanged: authState.isLoading
                                          ? null
                                          : (checked) {
                                              setState(() {
                                                _acceptedTerms =
                                                    checked ?? false;
                                                if (_acceptedTerms) {
                                                  _showTermsError = false;
                                                }
                                              });
                                            },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Topluluk üyelik kurallarını ve aydınlatma metnini okudum, onaylıyorum.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AuthPalette.gray600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_showTermsError) ...[
                            const SizedBox(height: 6),
                            const Text(
                              'Devam etmek için aydınlatma metnini onaylamalısınız.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AuthPalette.errorDark,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          AuthPrimaryButton(
                            buttonKey: const Key('register_submit_button'),
                            label: 'Kayıt Ol',
                            isLoading: authState.isLoading,
                            onPressed: _handleRegister,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 5. Alt Giriş Yönlendirme Satırı (Wrap: dar ekranlarda taşmayı önler)
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Zaten hesabın var mı?',
                          style: TextStyle(
                            fontSize: 14,
                            color: AuthPalette.gray600,
                          ),
                        ),
                        TextButton(
                          key: const Key('register_go_to_login_button'),
                          onPressed: authState.isLoading ? null : _goToLogin,
                          style: TextButton.styleFrom(
                            foregroundColor: AuthPalette.electric600,
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Giriş Yap'),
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
