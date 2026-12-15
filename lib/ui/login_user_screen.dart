import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:first_app/auth/auth_repository.dart';
import 'package:first_app/config/app_config.dart';

const sizeImage =
    'https://cdn.21st.dev/assets/mirror/f4/f48e20bd4dcdcf2ca40eafe923e1134d17f43dce1c5bff8f1b96b7301e126ec3.png';
const googleLogo =
    'https://cdn.21st.dev/assets/mirror/1c/1cfd0c4e7a6f38863315799a1bb09f981d08df39353f5f1467aec59e328e1bbd.svg';
const gray900 = Color(0xFF111827);
const gray500 = Color(0xFF6B7280);
const gray300 = Color(0xFFD1D5DB);
const indigo = Color(0xFF6366F1);

class LoginUserScreen extends StatefulWidget {
  const LoginUserScreen({
    super.key,
    this.onLogin,
    this.onGoogle,
    this.onForgotPassword,
    this.onSignUp,
  });

  final Future<void> Function(String email, String password, bool remember)?
  onLogin;
  final Future<void> Function(String idToken)? onGoogle;
  final VoidCallback? onForgotPassword;
  final VoidCallback? onSignUp;

  @override
  State<LoginUserScreen> createState() => _LoginUserScreenState();
}

class _LoginUserScreenState extends State<LoginUserScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final passWord = TextEditingController();
  bool remember = false;
  bool hiddenPassWord = true;
  bool loading = false;
  Future<void>? googleInitialization;

  @override
  void dispose() {
    super.dispose();
    email.dispose();
    passWord.dispose();
  }

  Future<void> signInWithGoogle() async {
    if (loading) return;
    if (widget.onGoogle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google login is not configured.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => loading = true);
    try {
      googleInitialization ??= GoogleSignIn.instance.initialize(
        clientId: kIsWeb ? AppConfig.googleWebClientId : null,
        serverClientId: AppConfig.googleServerClientId,
      );
      await googleInitialization;
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google did not return an ID token.');
      }
      await widget.onGoogle!(idToken);
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.description ?? 'Google sign-in failed. Please try again.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        final message = error is AuthException
            ? error.message
            : 'Google sign-in failed. Please try again.';
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> submit() async {
    if (loading || !formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => loading = true);
    try {
      await widget.onLogin?.call(email.text.trim(), passWord.text, remember);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login fail please try again !')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  InputDecoration inputDecoration(
    String hint,
    IconData icon, {
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: gray500, fontSize: 14),
      prefixIcon: Icon(icon, size: 18, color: gray500),
      suffix: suffix,
      enabledBorder: border(gray300),
      focusedBorder: border(indigo),
      errorBorder: border(Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 768;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          if (isWide)
            Expanded(
              child: Image.network(
                sizeImage,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: Color(0xFFEEF2FF)),
              ),
            ),
          Expanded(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: buildForm(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildForm() {
    const muted = TextStyle(color: gray500, fontSize: 14);

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Sign in',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w500,
              color: gray900,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Welcome back! Please sign in to continue',
            textAlign: TextAlign.center,
            style: muted,
          ),
          const SizedBox(height: 32),
          TextButton(
            onPressed: loading ? null : signInWithGoogle,
            style: TextButton.styleFrom(
              backgroundColor: gray500.withValues(alpha: 0.1),
              minimumSize: const Size.fromHeight(48),
              shape: const StadiumBorder(),
            ),
            child: loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.network(
                        googleLogo,
                        height: 20,
                        semanticsLabel: 'Google',
                        placeholderBuilder: (_) => const Icon(Icons.login),
                      ),
                      const SizedBox(width: 12),
                      const Text('Continue with Google'),
                    ],
                  ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Row(
              children: [
                Expanded(child: Divider(color: gray300)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or sign in with email', style: muted),
                ),
                Expanded(child: Divider(color: gray300)),
              ],
            ),
          ),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: inputDecoration('Email id', Icons.mail_outline),
            validator: (v) {
              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(v?.trim() ?? '');
              return ok ? null : 'Enter a valid email';
            },
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: passWord,
            obscureText: hiddenPassWord,
            autofillHints: const [AutofillHints.password],
            onFieldSubmitted: (_) => submit(),
            decoration: inputDecoration(
              'Password',
              Icons.lock_outline,
              suffix: IconButton(
                tooltip: hiddenPassWord ? 'Show password' : 'Hide password',
                icon: Icon(
                  hiddenPassWord
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () =>
                    setState(() => hiddenPassWord = !hiddenPassWord),
              ),
            ),
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter your password' : null,
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: remember,
                    activeColor: indigo,
                    onChanged: (v) => setState(() => remember = v ?? false),
                  ),
                  const Text('Remember me', style: muted),
                ],
              ),
              TextButton(
                onPressed: widget.onForgotPassword,
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    color: gray500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: loading ? null : submit,
            style: FilledButton.styleFrom(
              backgroundColor: indigo,
              minimumSize: const Size.fromHeight(44),
              shape: const StadiumBorder(),
            ),
            child: loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Login'),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Don’t have an account?', style: muted),
              TextButton(
                onPressed: widget.onSignUp,
                child: const Text('Sign up', style: TextStyle(color: indigo)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
