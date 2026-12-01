import 'dart:async';

import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/config/institution_brand.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../routing/app_routes.dart';
import '../data/auth_api_service.dart';
import '../data/password_reset_flow.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.authApi,
    required this.authSession,
    this.notice,
    super.key,
  });

  final AuthApi authApi;
  final AuthSession authSession;
  final String? notice;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _customerNumber = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _customerNumber.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final token = await widget.authApi.login(
        customerNumber: _customerNumber.text.trim(),
        password: _password.text,
      );
      await widget.authSession.saveAccessToken(token);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to sign in. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'WELCOME BACK',
      title: InstitutionBrand.name,
      subtitle:
          'Sign in with the customer number registered with ${InstitutionBrand.name}.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Customer number',
                controller: _customerNumber,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.text,
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppStrings.of(context).text('Enter your customer number.')
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: AppStrings.of(context).text('Password'),
                  suffixIcon: IconButton(
                    tooltip: AppStrings.of(
                      context,
                    ).text(_showPassword ? 'Hide password' : 'Show password'),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? AppStrings.of(context).text('Enter your password.')
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.forgotPassword),
                  child: const LocalizedText('Forgot password?'),
                ),
              ),
              if (widget.notice != null) ...[
                _InlineMessage(message: widget.notice!, isError: false),
                const SizedBox(height: AppSpacing.md),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Sign in',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: () => context.go(AppRoutes.register),
          child: const LocalizedText(
            'New to mobile banking? Register your account',
          ),
        ),
      ],
    );
  }
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.authApi,
    required this.resetFlow,
    super.key,
  });

  final AuthApi authApi;
  final PasswordResetFlow resetFlow;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _customerNumber = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.resetFlow.clear();
  }

  @override
  void dispose() {
    _customerNumber.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final customerNumber = _customerNumber.text.trim();
    try {
      final result = await widget.authApi.requestPasswordReset(customerNumber);
      if (mounted) {
        context.go(
          AppRoutes.resetOtp,
          extra: PasswordResetOtpArgs(
            customerNumber: customerNumber,
            notice: result.message,
          ),
        );
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to start password reset. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'ACCOUNT RECOVERY',
      title: 'Reset your\npassword.',
      subtitle: 'Enter your customer number. If the account is eligible, a reset code will be sent to the phone number on file.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Customer number',
                controller: _customerNumber,
                textInputAction: TextInputAction.done,
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppStrings.of(context).text('Enter your customer number.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Send reset code',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const LocalizedText('Back to sign in'),
        ),
      ],
    );
  }
}

class PasswordResetOtpPage extends StatefulWidget {
  const PasswordResetOtpPage({
    required this.authApi,
    required this.resetFlow,
    required this.args,
    super.key,
  });

  final AuthApi authApi;
  final PasswordResetFlow resetFlow;
  final PasswordResetOtpArgs args;

  @override
  State<PasswordResetOtpPage> createState() => _PasswordResetOtpPageState();
}

class _PasswordResetOtpPageState extends State<PasswordResetOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  String? _error;
  late String _notice;
  int _cooldownSeconds = 60;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _notice = widget.args.notice;
    _runCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final grant = await widget.authApi.verifyPasswordResetOtp(
        customerNumber: widget.args.customerNumber,
        otp: _otp.text.trim(),
      );
      widget.resetFlow.storeResetToken(grant.token, expiresIn: grant.expiresIn);
      if (mounted) context.go(AppRoutes.newPassword);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to verify the code. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    if (_cooldownSeconds > 0 || _isResending) return;
    setState(() {
      _isResending = true;
      _error = null;
    });
    try {
      final result = await widget.authApi.requestPasswordReset(
        widget.args.customerNumber,
      );
      if (mounted) {
        setState(() => _notice = result.message);
        _startCooldown();
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
        if (exception.statusCode == 429) {
          _startCooldown();
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to resend the code. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = 60);
    _runCooldown();
  }

  void _runCooldown() {
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'VERIFY RESET REQUEST',
      title: 'Check your\nphone.',
      subtitle:
          'Enter the six-digit code sent to the phone number on file for ${widget.args.customerNumber}.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _InlineMessage(message: _notice, isError: false),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Six-digit code',
                controller: _otp,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim())
                    ? AppStrings.of(context).text('Enter the six-digit code.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Verify reset code',
                onPressed: _verify,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: _cooldownSeconds > 0 || _isResending ? null : _resend,
          child: LocalizedText(
            _cooldownSeconds > 0
                ? 'Resend code in ${_formatDuration(_cooldownSeconds)}'
                : 'Resend reset code',
          ),
        ),
        TextButton(
          onPressed: () {
            widget.resetFlow.clear();
            context.go(AppRoutes.forgotPassword);
          },
          child: const LocalizedText('Use a different customer number'),
        ),
      ],
    );
  }
}

class RegistrationStartPage extends StatefulWidget {
  const RegistrationStartPage({required this.authApi, super.key});

  final AuthApi authApi;

  @override
  State<RegistrationStartPage> createState() => _RegistrationStartPageState();
}

class _RegistrationStartPageState extends State<RegistrationStartPage> {
  final _formKey = GlobalKey<FormState>();
  final _customerNumber = TextEditingController();
  bool _isLoading = false;
  String? _message;
  String? _error;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _customerNumber.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_cooldownSeconds > 0 || !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _message = null;
    });
    try {
      final result = await widget.authApi.startRegistration(
        _customerNumber.text.trim(),
      );
      if (!mounted) return;
      setState(() => _message = result.message);
      _startCooldown(60);
      context.go(AppRoutes.registrationOtp, extra: _customerNumber.text.trim());
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
        if (exception.statusCode == 429) {
          _startCooldown(60);
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to send a code. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'FIRST-TIME SETUP',
      title: 'Activate your\nmobile access.',
      subtitle: 'Enter your customer number. We will send a one-time code to the phone number already on your account.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Customer number',
                controller: _customerNumber,
                textInputAction: TextInputAction.done,
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppStrings.of(context).text('Enter your customer number.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _message!, isError: false),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: _cooldownSeconds > 0
                    ? 'Resend in ${_formatDuration(_cooldownSeconds)}'
                    : 'Send verification code',
                onPressed: _cooldownSeconds > 0 ? null : _sendCode,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const LocalizedText('Already registered? Sign in'),
        ),
      ],
    );
  }
}

class RegistrationOtpPage extends StatefulWidget {
  const RegistrationOtpPage({
    required this.authApi,
    required this.customerNumber,
    super.key,
  });

  final AuthApi authApi;
  final String customerNumber;

  @override
  State<RegistrationOtpPage> createState() => _RegistrationOtpPageState();
}

class _RegistrationOtpPageState extends State<RegistrationOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  String? _error;
  String? _notice;
  int _cooldownSeconds = 60;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _runCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final token = await widget.authApi.verifyRegistration(
        customerNumber: widget.customerNumber,
        otp: _otp.text.trim(),
      );
      if (mounted) {
        context.go(AppRoutes.setPassword, extra: token);
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to verify the code. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resend() async {
    if (_cooldownSeconds > 0 || _isResending) return;
    setState(() {
      _isResending = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await widget.authApi.startRegistration(
        widget.customerNumber,
      );
      if (mounted) {
        setState(() => _notice = result.message);
        _startCooldown();
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
        if (exception.statusCode == 429) {
          _startCooldown();
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to resend the code. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = 60);
    _runCooldown();
  }

  void _runCooldown() {
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'VERIFY YOUR NUMBER',
      title: 'Enter your\nverification code.',
      subtitle:
          'Type the six-digit code sent to the phone number on file for ${widget.customerNumber}.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Six-digit code',
                controller: _otp,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    value == null || !RegExp(r'^\d{6}$').hasMatch(value.trim())
                    ? AppStrings.of(context).text('Enter the six-digit code.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              if (_notice != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _notice!, isError: false),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Verify code',
                onPressed: _verify,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _cooldownSeconds > 0 ? null : _resend,
          child: LocalizedText(
            _cooldownSeconds > 0
                ? 'Resend code in ${_formatDuration(_cooldownSeconds)}'
                : 'Resend verification code',
          ),
        ),
        TextButton(
          onPressed: () => context.go(AppRoutes.register),
          child: const LocalizedText('Use a different customer number'),
        ),
      ],
    );
  }
}

class SetPasswordPage extends StatefulWidget {
  const SetPasswordPage({
    required this.authApi,
    required this.authSession,
    required this.registrationToken,
    super.key,
  });

  final AuthApi authApi;
  final AuthSession authSession;
  final String registrationToken;

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmation = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return AppStrings.of(context).text('Use at least 8 characters.');
    }
    if (!RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[A-Z]').hasMatch(value)) {
      return AppStrings.of(context)
          .text('Include both uppercase and lowercase letters.');
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return AppStrings.of(context).text('Include at least one number.');
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final token = await widget.authApi.completeRegistration(
        registrationToken: widget.registrationToken,
        password: _password.text,
        passwordConfirmation: _confirmation.text,
      );
      await widget.authSession.saveAccessToken(token);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to finish registration. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'SECURE YOUR ACCOUNT',
      title: 'Create your\npassword.',
      subtitle: 'Choose a password with at least 8 characters, uppercase and lowercase letters, and a number.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: AppStrings.of(context).text('Password'),
                  suffixIcon: IconButton(
                    tooltip: AppStrings.of(
                      context,
                    ).text(_showPassword ? 'Hide password' : 'Show password'),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _confirmation,
                obscureText: !_showConfirmation,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: AppStrings.of(context).text('Confirm password'),
                  suffixIcon: IconButton(
                    tooltip: AppStrings.of(context).text(
                      _showConfirmation ? 'Hide password' : 'Show password',
                    ),
                    onPressed: () =>
                        setState(() => _showConfirmation = !_showConfirmation),
                    icon: Icon(
                      _showConfirmation
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (value) => value != _password.text
                    ? AppStrings.of(context).text('The passwords do not match.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Create password',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({
    required this.authApi,
    required this.authSession,
    required this.resetFlow,
    super.key,
  });

  final AuthApi authApi;
  final AuthSession authSession;
  final PasswordResetFlow resetFlow;

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmation = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return AppStrings.of(context).text('Use at least 8 characters.');
    }
    if (!RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[A-Z]').hasMatch(value)) {
      return AppStrings.of(context)
          .text('Include both uppercase and lowercase letters.');
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return AppStrings.of(context).text('Include at least one number.');
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final resetToken = widget.resetFlow.resetToken;
    if (resetToken == null) {
      setState(() {
        _error = 'Your reset request has expired. Please start again.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await widget.authApi.resetPassword(
        resetToken: resetToken,
        password: _password.text,
        passwordConfirmation: _confirmation.text,
      );
      if (!mounted) return;

      widget.resetFlow.clear();
      context.go(AppRoutes.login, extra: result.message);
      try {
        await widget.authSession.expireSession();
      } catch (_) {
        // The reset endpoint revoked server tokens; stay signed out locally.
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to reset your password. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthPageFrame(
      eyebrow: 'NEW PASSWORD',
      title: 'Choose a new\npassword.',
      subtitle: 'Use at least 8 characters with uppercase and lowercase letters and a number.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: AppStrings.of(context).text('New password'),
                  suffixIcon: IconButton(
                    tooltip: AppStrings.of(
                      context,
                    ).text(_showPassword ? 'Hide password' : 'Show password'),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
                validator: _validatePassword,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _confirmation,
                obscureText: !_showConfirmation,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: AppStrings.of(context)
                      .text('Confirm new password'),
                  suffixIcon: IconButton(
                    tooltip: AppStrings.of(context).text(
                      _showConfirmation ? 'Hide password' : 'Show password',
                    ),
                    onPressed: () =>
                        setState(() => _showConfirmation = !_showConfirmation),
                    icon: Icon(
                      _showConfirmation
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
                validator: (value) => value != _password.text
                    ? AppStrings.of(context).text('The passwords do not match.')
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _InlineMessage(message: _error!, isError: true),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: 'Reset password',
                onPressed: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: () {
            widget.resetFlow.clear();
            context.go(AppRoutes.login);
          },
          child: const LocalizedText('Cancel and return to sign in'),
        ),
      ],
    );
  }
}

class _AuthPageFrame extends StatelessWidget {
  const _AuthPageFrame({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.surface,
              Color.lerp(
                colors.surface,
                colors.primary,
                isDark ? 0.08 : 0.025,
              )!,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Container(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppSpacing.lg * 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: colors.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.20 : 0.07,
                          ),
                          blurRadius: 34,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: LocaleSelector(),
                        ),
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: colors.outlineVariant.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                            padding: const EdgeInsets.all(5),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                InstitutionBrand.logoAssetPath,
                                width: 64,
                                height: 64,
                                fit: BoxFit.contain,
                                semanticLabel: AppStrings.of(context)
                                    .text('${InstitutionBrand.name} logo'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LocalizedText(
                          eyebrow,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: colors.secondary,
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w800,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        LocalizedText(
                          title,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: LocalizedText(
                              subtitle,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ...children,
                        const SizedBox(height: AppSpacing.lg),
                        Divider(color: colors.outlineVariant),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            LocalizedText(
                              '${InstitutionBrand.name} secure access',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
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

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: LocalizedText(message, style: TextStyle(color: color)),
    );
  }
}

String _formatDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return '$minutes:${remainder.toString().padLeft(2, '0')}';
}
