import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../viewmodels/theme_view_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _password2Controller = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isPassword2Visible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _password2Controller.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color? bg}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: bg),
    );
  }

  String _normalizeName(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isLoading) return;

    setState(() => _isLoading = true);

    final first = _normalizeName(_firstNameController.text);
    final last = _normalizeName(_lastNameController.text);
    final fullName = _normalizeName('$first $last');
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();

    UserCredential? cred;
    User? user;

    try {
      debugPrint('REGISTER: start');

      // 1) Auth kayıt (timeout şart)
      debugPrint('REGISTER: before createUser');
      cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: pass)
          .timeout(const Duration(seconds: 15));
      debugPrint('REGISTER: after createUser');

      user = cred.user;
      if (user == null) throw Exception('Kullanıcı oluşturulamadı (user null)');

      // 2) displayName set (timeout)
      if (fullName.isNotEmpty) {
        debugPrint('REGISTER: before updateDisplayName');
        await user.updateDisplayName(fullName).timeout(const Duration(seconds: 10));
        await user.reload().timeout(const Duration(seconds: 10));
        user = FirebaseAuth.instance.currentUser;
        debugPrint('REGISTER: after updateDisplayName');
      }

      // 3) Firestore yaz (timeout)
      // Eğer Firestore rules yüzünden sorun çıkarsa bile burada yakalayıp devam edeceğiz.
      try {
        debugPrint('REGISTER: before firestore set');
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .set({
              'uid': user.uid,
              'email': user.email,
              'name': fullName,
              'firstName': first,
              'lastName': last,
              'createdAt': FieldValue.serverTimestamp(),
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true))
            .timeout(const Duration(seconds: 15));
        debugPrint('REGISTER: after firestore set');
      } catch (e) {
        // Firestore yazılamadıysa bile Auth kaydı oldu → kullanıcıyı bloklama
        debugPrint('REGISTER: firestore write failed: $e');
      }

      if (!mounted) return;

      _snack('Kayıt başarılı ✅', bg: Colors.green);

      // küçük bekleme
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;

      // ✅ Login'e dön + email'i argümanla gönder
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
        arguments: {'email': email},
      );
    } on TimeoutException {
      _snack('Bağlantı yavaş. Tekrar dene.', bg: Colors.redAccent);
    } on FirebaseAuthException catch (e) {
      String msg = e.message ?? e.code;

      if (e.code == 'operation-not-allowed') {
        msg = 'Firebase’de Email/Password Sign-in kapalı. Console’dan aç.';
      } else if (e.code == 'email-already-in-use') {
        msg = 'Bu e-posta zaten kayıtlı.';
      } else if (e.code == 'invalid-email') {
        msg = 'Geçersiz e-posta formatı.';
      } else if (e.code == 'weak-password') {
        msg = 'Şifre zayıf (en az 6 karakter).';
      } else if (e.code == 'network-request-failed') {
        msg = 'İnternet bağlantısı yok gibi.';
      }

      _snack(msg, bg: Colors.redAccent);
    } catch (e) {
      _snack('Beklenmeyen hata: $e', bg: Colors.redAccent);
    } finally {
      // ✅ ne olursa olsun spinner kapansın
      if (mounted) setState(() => _isLoading = false);
      debugPrint('REGISTER: finally -> loading false');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        final isDark = themeViewModel.isDarkMode;

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: isDark ? AppColors.darkOnSurface : AppColors.lightOnSurface,
            title: const Text('Kayıt Ol'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _firstNameController,
                        decoration: const InputDecoration(labelText: 'Ad'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Ad gerekli' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastNameController,
                        decoration: const InputDecoration(labelText: 'Soyad'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Soyad gerekli' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'E-posta'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'E-posta gerekli';
                          if (!v.contains('@')) return 'Geçerli bir e-posta girin';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Şifre gerekli';
                          if (v.length < 6) return 'Şifre en az 6 karakter olmalı';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password2Controller,
                        obscureText: !_isPassword2Visible,
                        decoration: InputDecoration(
                          labelText: 'Şifre (Tekrar)',
                          suffixIcon: IconButton(
                            icon: Icon(_isPassword2Visible ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _isPassword2Visible = !_isPassword2Visible),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Şifre tekrarı gerekli';
                          if (v != _passwordController.text) return 'Şifreler aynı değil';
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Kayıt Ol'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
