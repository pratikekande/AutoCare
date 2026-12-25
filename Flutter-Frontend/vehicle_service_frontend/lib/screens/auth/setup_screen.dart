import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/auth/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/labeled_field.dart';

/// Shown only on first launch, when no admin exists yet.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopName = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _visible = <TextEditingController>{};

  @override
  void dispose() {
    _shopName.dispose();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().completeSetup(
        _shopName.text.trim(), _username.text.trim(), _password.text);
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String? Function(String) validate, {
    bool obscure = false,
  }) {
    final shown = _visible.contains(controller);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: LabeledField(
        label: label,
        child: TextFormField(
          controller: controller,
          obscureText: obscure && !shown,
          decoration: InputDecoration(
            suffixIcon: obscure
                ? IconButton(
                    tooltip: shown ? 'Hide password' : 'Show password',
                    icon: Icon(
                      shown
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => shown
                        ? _visible.remove(controller)
                        : _visible.add(controller)),
                  )
                : null,
          ),
          validator: (v) => validate(v ?? ''),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) => Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Set up your service center',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textHeading,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _field('Service Center Name', _shopName,
                            (v) => v.trim().isEmpty ? 'Required' : null),
                        _field(
                            'Username',
                            _username,
                            (v) => v.trim().length < 3
                                ? 'At least 3 characters'
                                : null),
                        _field(
                          'Password',
                          _password,
                          (v) => v.length < 8 ? 'At least 8 characters' : null,
                          obscure: true,
                        ),
                        _field(
                          'Confirm Password',
                          _confirm,
                          (v) => v != _password.text
                              ? 'Passwords do not match'
                              : null,
                          obscure: true,
                        ),
                        if (state.error != null) ...[
                          Text(
                            state.error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.danger, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                        ],
                        ElevatedButton(
                          onPressed: state.loading ? null : _submit,
                          child: Text(
                              state.loading ? 'Saving...' : 'Finish Setup'),
                        ),
                      ],
                    ),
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