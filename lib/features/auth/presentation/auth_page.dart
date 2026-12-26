import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../data/api_client.dart';

const _green = Color(0xFF205B45);
const _ink = Color(0xFF17251F);

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key, required this.register});
  final bool register;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _firm = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;

  @override
  void dispose() {
    _firm.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(sessionProvider.notifier);
    final success = widget.register
        ? await controller.register(
            firmName: _firm.text,
            name: _name.text,
            email: _email.text,
            password: _password.text,
          )
        : await controller.login(_email.text, _password.text);
    if (success && mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final narrow = MediaQuery.sizeOf(context).width < 800;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F5),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8ECE7)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C18241D),
                    blurRadius: 30,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: narrow
                  ? _formPanel(session)
                  : Row(
                      children: [
                        Expanded(flex: 5, child: _brandPanel()),
                        Expanded(flex: 6, child: _formPanel(session)),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandPanel() => Container(
    constraints: const BoxConstraints(minHeight: 560),
    padding: const EdgeInsets.all(38),
    color: const Color(0xFF204F3D),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.balance_rounded, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text(
              'CounselOS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 170),
        const Text(
          'Your practice,\nwith room to think.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 31,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'Bring your clients, matters and day-to-day work into one calm workspace.',
          style: TextStyle(color: Color(0xFFD5E4D9), fontSize: 13, height: 1.6),
        ),
        const SizedBox(height: 56),
      ],
    ),
  );

  Widget _formPanel(SessionState session) => Padding(
    padding: const EdgeInsets.fromLTRB(34, 38, 34, 30),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.register ? 'Create your firm workspace' : 'Welcome back',
                style: const TextStyle(
                  color: _ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                widget.register
                    ? 'Set up your firm and owner account to get started.'
                    : 'Sign in to continue to your practice.',
                style: const TextStyle(color: Color(0xFF78857C), fontSize: 12),
              ),
              const SizedBox(height: 24),
              if (widget.register) ...[
                _field(
                  controller: _firm,
                  label: 'Firm name',
                  icon: Icons.business_outlined,
                  validator: (value) =>
                      _required(value, 'Enter your firm name'),
                ),
                const SizedBox(height: 13),
                _field(
                  controller: _name,
                  label: 'Your full name',
                  icon: Icons.person_outline,
                  validator: (value) => _required(value, 'Enter your name'),
                ),
                const SizedBox(height: 13),
              ],
              _field(
                controller: _email,
                label: 'Work email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value != null && value.contains('@')
                    ? null
                    : 'Enter a valid email address',
              ),
              const SizedBox(height: 13),
              _field(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_outline,
                obscureText: !_showPassword,
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                  ),
                ),
                validator: (value) => value != null && value.length >= 12
                    ? null
                    : 'Use at least 12 characters',
              ),
              if (!widget.register)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.go(
                      '/forgot-password?email=${Uri.encodeQueryComponent(_email.text.trim())}',
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: _green,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text('Forgot password?'),
                  ),
                ),
              if (session.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  session.error!,
                  style: const TextStyle(
                    color: Color(0xFFB4473D),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: session.busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: session.busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(widget.register ? 'Create workspace' : 'Sign in'),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      widget.register
                          ? 'Already have an account?'
                          : 'New to CounselOS?',
                      style: const TextStyle(
                        color: Color(0xFF78857C),
                        fontSize: 12,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.go(widget.register ? '/login' : '/register'),
                      child: Text(
                        widget.register ? 'Sign in' : 'Create an account',
                        style: const TextStyle(
                          color: _green,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboardType,
    obscureText: obscureText,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 18),
      suffixIcon: suffixIcon,
      labelStyle: const TextStyle(fontSize: 12),
      filled: true,
      fillColor: const Color(0xFFFCFDFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE4E9E3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: const BorderSide(color: Color(0xFFE4E9E3)),
      ),
    ),
  );

  String? _required(String? value, String message) =>
      value == null || value.trim().length < 2 ? message : null;
}

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key, this.initialEmail = ''});
  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  late final TextEditingController _email = TextEditingController(
    text: widget.initialEmail,
  );
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(apiClientProvider).requestPasswordReset(_email.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _sent = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = apiErrorMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFlowPage(
    title: _sent ? 'Check your email' : 'Reset your password',
    description: _sent
        ? 'If an active account matches ${_email.text.trim()}, password reset instructions are on the way.'
        : 'Enter your work email and we’ll send a link to reset your password.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_sent) ...[
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Work email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) => value != null && value.contains('@')
                  ? null
                  : 'Enter a valid email address',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFFB4473D), fontSize: 13),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Send reset link'),
          ),
        ] else ...[
          if (kDebugMode) ...[
            const SizedBox(height: 4),
            const Text(
              'For local development, the reset link is printed in the backend terminal.',
              style: TextStyle(color: Color(0xFF78857C), fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.go('/login'),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Back to sign in'),
          ),
        ],
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Return to sign in'),
        ),
      ],
    ),
  );
}

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key, required this.token});
  final String token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _showPassword = false;
  bool _busy = false;
  bool _completed = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(apiClientProvider)
          .resetPassword(token: widget.token, password: _password.text);
      if (mounted) {
        setState(() {
          _busy = false;
          _completed = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = apiErrorMessage(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFlowPage(
    title: _completed ? 'Password updated' : 'Choose a new password',
    description: _completed
        ? 'Your password has been reset. Sign in with your new password.'
        : 'Choose a password with at least 12 characters.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_completed)
          FilledButton(
            onPressed: () => context.go('/login'),
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Go to sign in'),
          )
        else if (widget.token.isEmpty)
          Column(
            children: [
              const Text(
                'This reset link is missing its token. Request a new link to continue.',
                style: TextStyle(color: Color(0xFFB4473D), fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/forgot-password'),
                child: const Text('Request a new link'),
              ),
            ],
          )
        else ...[
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _password,
                  obscureText: !_showPassword,
                  decoration: InputDecoration(
                    labelText: 'New password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _showPassword
                          ? 'Hide password'
                          : 'Show password',
                      onPressed: () =>
                          setState(() => _showPassword = !_showPassword),
                      icon: Icon(
                        _showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  validator: (value) => value != null && value.length >= 12
                      ? null
                      : 'Use at least 12 characters',
                ),
                const SizedBox(height: 13),
                TextFormField(
                  controller: _confirm,
                  obscureText: !_showPassword,
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (value) =>
                      value == _password.text ? null : 'Passwords do not match',
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFFB4473D), fontSize: 13),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Update password'),
          ),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Return to sign in'),
          ),
        ],
      ],
    ),
  );
}

class _AuthFlowPage extends StatelessWidget {
  const _AuthFlowPage({
    required this.title,
    required this.description,
    required this.child,
  });
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF7F8F5),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8ECE7)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C18241D),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2EC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.balance_rounded, color: _green),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'CounselOS',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF78857C),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}
