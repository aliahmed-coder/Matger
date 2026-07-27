// lib/resources/features/auth/screen/login_screen.dart

import 'package:e_commerce/resources/core/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSignUp = false;
  bool _isObscure = true;
  bool _isConfirmObscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    if (_isSignUp) {
      ref.read(authProvider.notifier).register(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    } else {
      ref.read(authProvider.notifier).login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    }
  }

  Widget _buildSubmitButton(bool isLoading) {
    final l10n = AppLocalizations.of(context);
    return ElevatedButton(
      onPressed: isLoading ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      ),
      child: isLoading
          ? const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      )
          : Text(
        _isSignUp ? (l10n?.createAccount ?? 'Create Account') : (l10n?.signIn ?? 'Sign In'),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildToggleAuthModeText() {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isSignUp ? (l10n?.alreadyHaveAccount ?? 'Already have an account? ') : (l10n?.noAccountYet ?? "Don't have an account? "),
          style: const TextStyle(color: Colors.grey),
        ),
        TextButton(
          onPressed: () {
            _formKey.currentState?.reset();
            setState(() {
              _isSignUp = !_isSignUp;
            });
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            _isSignUp ? (l10n?.signIn ?? 'Sign In') : (l10n?.createAccount ?? 'Create Account'),
            style: TextStyle(
              color: _isSignUp ? AppColors.success : AppColors.primaryLight,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    // --- BULLETPROOF RIVERPOD LISTEN PATTERN FOR BACKEND INTERACTIONS ---
    ref.listen<AsyncValue<void>>(authProvider, (previous, next) {
      // 1. ONLY trigger success if we just finished loading and have data without error
      if (!next.isLoading && next.hasValue && !next.hasError && previous?.isLoading == true) {
        // Trigger a silent manual refresh of the current profile provider so the app updates immediately
        ref.invalidate(currentUserProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isSignUp ? (l10n?.accountCreated ?? 'Account created') : (l10n?.welcomeBack ?? 'Welcome back')),
            backgroundColor: AppColors.success,
          ),
        );
        // Navigate cleanly to home page
        context.go('/');
      }

      // 2. ALWAYS trigger the red snackbar if the state changes to an error status
      else if (next.hasError && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Create Account' : 'Sign In')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 32),
                    Text(
                      _isSignUp ? (l10n?.createYourAccount ?? 'Create your account') : (l10n?.signInToAccount ?? 'Sign in to your account'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Dynamic Full Name Field
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Visibility(
                        visible: _isSignUp,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n?.authFullName ?? 'Full Name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _nameController,
                                enabled: !isLoading,
                                autovalidateMode: AutovalidateMode.onUserInteraction,
                                decoration: InputDecoration(
                                  hintText: l10n?.authFullNameHint ?? 'Enter your full name',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (value) {
                                  if (_isSignUp && (value == null || value.trim().isEmpty)) {
                                    return l10n?.authEnterName ?? 'Enter your name';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Email Field
                    Text(l10n?.authEmail ?? 'Email Address', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: InputDecoration(
                        hintText: l10n?.authEmailHint ?? 'Enter your email address',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return l10n?.authEnterEmail ?? 'Enter your email';
                        if (!value.contains('@') || !value.contains('.')) return l10n?.authEnterValidEmail ?? 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Password Field
                    Text(l10n?.authPassword ?? 'Password', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      enabled: !isLoading,
                      obscureText: _isObscure,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: InputDecoration(
                        hintText: l10n?.authPasswordHint ?? 'Enter your password',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        suffixIcon: IconButton(
                          icon: Icon(_isObscure ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return l10n?.authPasswordRequired ?? 'Enter your password';

                        // --- NEW: Strict frontend validation mirroring the backend rules ---
                        if (_isSignUp) {
                          if (value.length < 8) {
                            return l10n?.authPasswordTooShort ?? 'Password must be at least 8 characters';
                          }
                          if (!value.contains(RegExp(r'[A-Z]'))) {
                            return l10n?.authPasswordNeedsUpper ?? 'Add at least one uppercase letter';
                          }
                          if (!value.contains(RegExp(r'[a-z]'))) {
                            return l10n?.authPasswordNeedsLower ?? 'Add at least one lowercase letter';
                          }
                        }

                        return null;
                      },
                    ),

                    // Dynamic Confirm Password Field
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: Visibility(
                        visible: _isSignUp,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 24),
                            Text(l10n?.authConfirmPassword ?? 'Confirm Password', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _confirmPasswordController,
                              enabled: !isLoading,
                              obscureText: _isConfirmObscure,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              decoration: InputDecoration(
                                hintText: l10n?.authConfirmPasswordHint ?? 'Re-enter your password',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                suffixIcon: IconButton(
                                  icon: Icon(_isConfirmObscure ? Icons.visibility_off : Icons.visibility),
                                  onPressed: () => setState(() => _isConfirmObscure = !_isConfirmObscure),
                                ),
                              ),
                              validator: (value) {
                                if (_isSignUp) {
                                  if (value == null || value.isEmpty) return l10n?.authConfirmRequired ?? 'Confirm your password';
                                  if (value != _passwordController.text) return l10n?.authPasswordsMismatch ?? "Passwords don't match";
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSubmitButton(isLoading),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: _buildToggleAuthModeText(),
            ),
          ],
        ),
      ),
    );
  }
}