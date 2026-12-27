import 'package:flutter/material.dart';

import '../components/appbutton.dart';
import '../components/auth_field.dart';
import '../components/auth_header.dart';
import '../controllers/authcontrol.dart';
import '../theme/colors.dart';

/// شاشة الدخول وإنشاء الحساب (نفس الشاشة، وضعين).
/// ما فيها منطق دخول: تستدعي AuthManager وتعرض أخطاءه.
/// وما تعرف وين تروح بعد النجاح: تنفذ onSuccess اللي تجيها من برا.
class LoginScreen extends StatefulWidget {
  final AuthManager auth;
  final VoidCallback onSuccess;
  final bool startInRegister; // يفتح مباشرة على إنشاء حساب

  const LoginScreen({
    super.key,
    required this.auth,
    required this.onSuccess,
    this.startInRegister = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isRegister = false;
  bool _loading = false;
  bool _hidePassword = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _isRegister = widget.startInRegister;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isRegister) {
        await widget.auth.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
      } else {
        await widget.auth.login(_email.text, _password.text);
      }
      if (!mounted) return;
      widget.onSuccess();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _isRegister = !_isRegister;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(
                title: _isRegister ? 'Create Account' : 'Welcome Back',
                subtitle: _isRegister
                    ? 'Join us for a healthier, brighter smile'
                    : 'Log in to manage your appointments',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    if (_isRegister) ...[
                      AuthField(
                        controller: _name,
                        label: 'Full name',
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AuthField(
                      controller: _email,
                      label: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    AuthField(
                      controller: _password,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscure: _hidePassword,
                      helper: _isRegister ? 'At least 6 characters' : null,
                      action: TextInputAction.done,
                      onSubmitted: _loading ? null : _submit,
                      suffix: IconButton(
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.tealMuted,
                        ),
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      _ErrorBox(message: _error!),
                    ],
                    const SizedBox(height: 22),
                    AppButton(
                      label: _isRegister ? 'Create Account' : 'Log In',
                      isLoading: _loading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _isRegister
                              ? 'Already have an account?'
                              : "Don't have an account?",
                          style: const TextStyle(
                            color: AppColors.tealMuted,
                            fontSize: 15,
                          ),
                        ),
                        TextButton(
                          onPressed: _loading ? null : _toggleMode,
                          child: Text(
                            _isRegister ? 'Log In' : 'Create Account',
                            style: const TextStyle(
                              color: AppColors.teal,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صندوق رسالة الخطأ (أحمر فاتح).
class _ErrorBox extends StatelessWidget {
  final String message;

  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.red.shade800,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
