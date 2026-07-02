import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/theme/app_colors.dart';
import '../viewmodels/theme_view_model.dart';

import 'register_screen.dart';
import 'main_navigation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  bool _didPrefillArgs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Register'dan email argümanı geldiyse otomatik doldur
    // Bunu sadece 1 kere çalıştırıyoruz.
    if (_didPrefillArgs) return;
    _didPrefillArgs = true;

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is Map) {
      final email = args['email'];
      if (email is String && email.trim().isNotEmpty) {
        _emailController.text = email.trim();
      }
    } else if (args is String && args.trim().isNotEmpty) {
      // eski format (arguments: email) gelirse
      _emailController.text = args.trim();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color? bg}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: bg),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
      );
    } on FirebaseAuthException catch (e) {
      String message = e.message ?? e.code;

      switch (e.code) {
        case "user-not-found":
          message = "Bu e-posta ile kayıtlı kullanıcı bulunamadı.";
          break;
        case "wrong-password":
          message = "Şifre yanlış.";
          break;
        case "invalid-email":
          message = "Geçersiz e-posta formatı.";
          break;
        case "too-many-requests":
          message = "Çok fazla deneme yapıldı. Lütfen biraz sonra tekrar deneyin.";
          break;
        case "network-request-failed":
          message = "İnternet bağlantısı yok gibi görünüyor.";
          break;
        case "operation-not-allowed":
          message = "Firebase Console'da Email/Password giriş yöntemi kapalı.";
          break;
      }

      _snack(message, bg: Colors.redAccent);
    } catch (e) {
      _snack("Beklenmeyen hata: $e", bg: Colors.redAccent);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _snack("Lütfen e-posta adresinizi girin", bg: Colors.redAccent);
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _snack("Şifre sıfırlama bağlantısı gönderildi ✅", bg: Colors.green);
    } on FirebaseAuthException catch (e) {
      _snack(e.message ?? e.code, bg: Colors.redAccent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        return Scaffold(
          backgroundColor: themeViewModel.isDarkMode
              ? AppColors.darkBackground
              : AppColors.lightBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // LOGO
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.cloud_outlined, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    'Hoş Geldiniz',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: themeViewModel.isDarkMode
                          ? AppColors.darkOnSurface
                          : AppColors.lightOnSurface,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    'Hesabınıza giriş yapın',
                    style: TextStyle(
                      fontSize: 16,
                      color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // FORM
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: themeViewModel.isDarkMode ? AppColors.darkSurface : AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: themeViewModel.isDarkMode
                              ? Colors.black.withValues(alpha: 0.2)
                              : Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(
                              color: themeViewModel.isDarkMode
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                              fontSize: 16,
                            ),
                            decoration: InputDecoration(
                              labelText: 'E-posta',
                              hintText: 'ornek@email.com',
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: themeViewModel.isDarkMode ? AppColors.white : AppColors.primary,
                              ),
                              filled: true,
                              fillColor: themeViewModel.isDarkMode
                                  ? AppColors.grey700.withValues(alpha: 0.3)
                                  : AppColors.grey50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'E-posta adresi gerekli';
                              if (!value.contains('@')) return 'Geçerli bir e-posta adresi girin';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Şifre
                          TextFormField(
                            controller: _passwordController,
                            obscureText: !_isPasswordVisible,
                            style: TextStyle(
                              color: themeViewModel.isDarkMode
                                  ? AppColors.darkOnSurface
                                  : AppColors.lightOnSurface,
                              fontSize: 16,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Şifre',
                              hintText: '••••••••',
                              prefixIcon: Icon(
                                Icons.lock_outline,
                                color: themeViewModel.isDarkMode ? AppColors.primaryLight : AppColors.primary,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                  color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600,
                                ),
                                onPressed: () {
                                  setState(() => _isPasswordVisible = !_isPasswordVisible);
                                },
                              ),
                              filled: true,
                              fillColor: themeViewModel.isDarkMode
                                  ? AppColors.grey700.withValues(alpha: 0.3)
                                  : AppColors.grey50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Şifre gerekli';
                              if (value.length < 6) return 'Şifre en az 6 karakter olmalı';
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _resetPassword,
                              child: Text(
                                'Şifremi Unuttum?',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text(
                                      'Giriş Yap',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Hesabınız yok mu? ',
                        style: TextStyle(
                          color: themeViewModel.isDarkMode ? AppColors.grey400 : AppColors.grey600,
                        ),
                      ),
                      TextButton(
                        onPressed: _goToRegister,
                        child: Text(
                          'Kayıt Ol',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
