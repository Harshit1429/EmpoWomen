import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/auth_controller.dart';
import 'package:empower/presentation/screens/auth/signup_screen.dart';
import 'package:empower/presentation/screens/home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  final AuthController _authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                CircleAvatar(radius: 40, backgroundColor: AppColors.primary.withOpacity(0.15), child: const Icon(Icons.shield, color: AppColors.primary, size: 42)),
                const SizedBox(height: 20),
                const Text('Welcome back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const Text('Your safety, one tap away.', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: _handleForgotPassword, child: const Text('Forgot password?')),
                ),
                const SizedBox(height: 12),
                Obx(() => _authController.errorMessage.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(_authController.errorMessage.value, style: const TextStyle(color: AppColors.sosRed)),
                      )
                    : const SizedBox.shrink()),
                Obx(() => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _authController.isLoading.value ? null : _handleLogin,
                        child: _authController.isLoading.value
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Log In'),
                      ),
                    )),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Get.to(() => const SignupScreen()),
                    child: const Text("Don't have an account? Sign up"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await _authController.signIn(email: _emailController.text.trim(), password: _passwordController.text);
    if (success) Get.offAll(() => const HomeScreen());
  }

  void _handleForgotPassword() {
    if (_emailController.text.trim().isEmpty) {
      Get.snackbar('Enter your email', 'Please enter your email above first.');
      return;
    }
    _authController.sendPasswordReset(_emailController.text.trim());
    Get.snackbar('Check your inbox', 'Password reset link sent.');
  }
}
