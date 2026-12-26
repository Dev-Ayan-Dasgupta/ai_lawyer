import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/api_client.dart';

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
                obscureText: true,
                validator: (value) => value != null && value.length >= 12
                    ? null
                    : 'Use at least 12 characters',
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
  }) => TextFormField(
    controller: controller,
    validator: validator,
    keyboardType: keyboardType,
    obscureText: obscureText,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 18),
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
