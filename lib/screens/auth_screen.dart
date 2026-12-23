import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_password_validator.dart';
import '../widgets/brut_button.dart';
import '../widgets/theme_toggle_button.dart';
import 'main_shell.dart';

enum AuthMode { login, signUp }

/// Email + password form used for both "Log In" and "Create an Account".
class AuthScreen extends StatefulWidget {
  final AuthMode mode;
  const AuthScreen({super.key, required this.mode});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _obscure = true;
  bool _busy = false;
  String? _error;
  PasswordValidationState _validationState = PasswordValidationState.idle;

  bool get _isLogin => widget.mode == AuthMode.login;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
      _validationState = PasswordValidationState.loading;
    });

    final auth = context.read<AuthProvider>();
    final email = _emailController.text;
    final password = _passwordController.text;
    final minDelay = Future.delayed(const Duration(milliseconds: 900));

    try {
      await Future.wait([
        if (_isLogin)
          auth.signIn(email: email, password: password)
        else
          auth.signUp(email: email, password: password),
        minDelay,
      ]);
      if (!mounted) return;

      setState(() => _validationState = PasswordValidationState.success);
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;

      // Clear the whole back stack so MainShell (with footer) becomes the root.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    } on AuthException catch (e) {
      await minDelay;
      if (!mounted) return;

      setState(() {
        _error = e.message;
        _validationState = PasswordValidationState.error;
      });

      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;

      setState(() {
        _busy = false;
        _validationState = PasswordValidationState.idle;
      });
    }
  }

  void _switchMode() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AuthScreen(mode: _isLogin ? AuthMode.signUp : AuthMode.login),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final bodyColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.8);
    final linkColor = isDark ? AppColors.darkPurple : AppColors.purple;

    final passwordToggle = IconButton(
      tooltip: _obscure ? 'Show password' : 'Hide password',
      icon: Icon(
        _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
        color: bodyColor,
      ),
      onPressed: () => setState(() => _obscure = !_obscure),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'LOG IN' : 'CREATE ACCOUNT'),
        actions: const [ThemeToggleButton(), SizedBox(width: 16)],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _validationState != PasswordValidationState.idle
                    ? Padding(
                        key: const ValueKey('validation_overlay'),
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: AnimatedPasswordValidationOverlay(
                          state: _validationState,
                          dotCount: _passwordController.text.length,
                          isDark: isDark,
                          errorMessage: _error,
                        ),
                      )
                    : Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          key: const ValueKey('auth_form'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _isLogin ? 'WELCOME BACK' : 'JOIN THE FUN',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isLogin
                                  ? 'Log in with your email and password.'
                                  : 'Create an account with your email and a password.',
                              style: TextStyle(fontSize: 15, color: bodyColor),
                            ),
                            const SizedBox(height: 24),
                            if (_error != null) ...[
                              _ErrorBanner(message: _error!, isDark: isDark),
                              const SizedBox(height: 16),
                            ],
                            _AuthField(
                              label: 'EMAIL',
                              hint: 'you@example.com',
                              controller: _emailController,
                              enabled: !_busy,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: AuthProvider.validateEmail,
                              onChanged: (_) {
                                if (_error != null) {
                                  setState(() => _error = null);
                                }
                              },
                              onSubmitted: (_) => FocusScope.of(context)
                                  .requestFocus(_passwordFocus),
                            ),
                            const SizedBox(height: 16),
                            _AuthField(
                              label: 'PASSWORD',
                              hint: _isLogin
                                  ? 'Your password'
                                  : 'At least ${AuthProvider.minPasswordLength} characters',
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              enabled: !_busy,
                              obscureText: _obscure,
                              suffixIcon: passwordToggle,
                              textInputAction: _isLogin
                                  ? TextInputAction.done
                                  : TextInputAction.next,
                              autofillHints: [
                                _isLogin
                                    ? AutofillHints.password
                                    : AutofillHints.newPassword,
                              ],
                              validator: _isLogin
                                  ? (value) => (value == null || value.isEmpty)
                                      ? 'Enter your password.'
                                      : null
                                  : AuthProvider.validateNewPassword,
                              onChanged: (_) {
                                if (_error != null) {
                                  setState(() => _error = null);
                                }
                              },
                              onSubmitted: (_) => _isLogin
                                  ? _submit()
                                  : FocusScope.of(context)
                                      .requestFocus(_confirmFocus),
                            ),
                            if (!_isLogin) ...[
                              const SizedBox(height: 16),
                              _AuthField(
                                label: 'CONFIRM PASSWORD',
                                hint: 'Repeat your password',
                                controller: _confirmController,
                                focusNode: _confirmFocus,
                                enabled: !_busy,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.newPassword
                                ],
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Confirm your password.';
                                  }
                                  if (value != _passwordController.text) {
                                    return 'Passwords do not match.';
                                  }
                                  return null;
                                },
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                            const SizedBox(height: 28),
                            BrutButton(
                              label: _isLogin ? 'LOG IN' : 'CREATE ACCOUNT',
                              style: BrutButtonStyle.lime,
                              loading: _busy,
                              onTap: _submit,
                            ),
                            const SizedBox(height: 16),
                            Center(
                              child: TextButton(
                                onPressed: _busy ? null : _switchMode,
                                style: TextButton.styleFrom(
                                  foregroundColor: linkColor,
                                ),
                                child: Text(
                                  _isLogin
                                      ? "Don't have an account? Create one"
                                      : 'Already have an account? Log in',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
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
  }
}

Color _errorColor(bool isDark) =>
    isDark ? AppColors.darkPink : const Color(0xFFC2185B);

class _ErrorBanner extends StatelessWidget {
  final String message;
  final bool isDark;
  const _ErrorBanner({required this.message, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = _errorColor(isDark);

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color, width: isDark ? 1.5 : 2.5),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontWeight: FontWeight.w700, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const _AuthField({
    required this.label,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.enabled = true,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.charcoal;
    final hintColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.charcoal.withValues(alpha: 0.5);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.charcoal;
    final focusColor = isDark ? AppColors.darkPurple : AppColors.purple;
    final errorColor = _errorColor(isDark);
    final width = isDark ? 1.5 : 2.5;

    OutlineInputBorder border(Color color, [double extra = 0]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width + extra),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          autocorrect: false,
          enableSuggestions: false,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          cursorColor: focusColor,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: hintColor),
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : Colors.white,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: border(borderColor),
            enabledBorder: border(borderColor),
            disabledBorder: border(borderColor),
            focusedBorder: border(focusColor, 0.5),
            errorBorder: border(errorColor),
            focusedErrorBorder: border(errorColor, 0.5),
            errorStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: errorColor,
            ),
          ),
        ),
      ],
    );
  }
}