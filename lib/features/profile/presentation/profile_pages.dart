import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/api_exception.dart';
import '../../../core/theme/financebase_theme.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_error_state.dart';
import '../../../core/widgets/app_loading_state.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../routing/app_routes.dart';
import '../data/account_media_picker.dart';
import '../data/customer_account_api.dart';
import '../data/customer_profile.dart';
import '../data/login_history_item.dart';
import '../../notifications/presentation/notification_center_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.accountApi,
    required this.mediaPicker,
    super.key,
  });

  final CustomerAccountApi accountApi;
  final AccountMediaPicker mediaPicker;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  CustomerProfile? _profile;
  PickedMedia? _pendingPhoto;
  bool _isLoading = true;
  bool _isUploadingPhoto = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final profile = await widget.accountApi.getProfile();
      if (mounted) setState(() => _profile = profile);
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to load your profile. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _editProfile() async {
    final profile = _profile;
    if (profile == null) return;
    final updated = await context.push<CustomerProfile>(
      AppRoutes.profileEdit,
      extra: profile,
    );
    if (updated != null && mounted) setState(() => _profile = updated);
  }

  Future<void> _choosePhoto({required bool useCamera}) async {
    try {
      final picked = await widget.mediaPicker.pickPhoto(useCamera: useCamera);
      if (picked == null || !mounted) return;
      final validation = validateProfilePhoto(picked);
      if (validation != null) {
        _showMessage(validation);
        return;
      }
      setState(() {
        _pendingPhoto = picked;
        _error = null;
      });
    } catch (_) {
      if (mounted) _showMessage('Unable to select a photo. Please try again.');
    }
  }

  Future<void> _uploadPhoto() async {
    final picked = _pendingPhoto;
    if (picked == null || _isUploadingPhoto) return;
    setState(() => _isUploadingPhoto = true);
    try {
      final photoUrl = await widget.accountApi.uploadProfilePhoto(
        bytes: picked.bytes,
        filename: picked.name,
      );
      var refreshed = _profile;
      try {
        refreshed = await widget.accountApi.getProfile();
      } catch (_) {
        refreshed = refreshed?.copyWith(photoUrl: photoUrl);
      }
      if (!mounted) return;
      setState(() {
        _profile = refreshed?.copyWith(photoUrl: photoUrl);
        _pendingPhoto = null;
      });
      _showMessage('Profile photo updated.');
    } on ApiException catch (exception) {
      if (mounted) _showMessage(exception.message);
    } catch (_) {
      if (mounted) {
        _showMessage('Unable to upload your photo. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: LocalizedText(message)));
  }

  @override
  Widget build(BuildContext context) {
    final unreadNotifications =
        NotificationCenterScope.maybeOf(context)?.unreadCount ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const LocalizedText('My profile'),
        actions: [
          const LocaleSelector(),
          if (_profile != null)
            IconButton(
              tooltip: AppStrings.of(context).text('Edit profile'),
              onPressed: _editProfile,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: _isLoading && _profile == null
          ? const AppLoadingState(message: 'Loading your profile...')
          : _error != null && _profile == null
          ? AppErrorState(
              message: _error!,
              onRetry: () {
                _loadProfile();
              },
            )
          : _profile == null
          ? const AppEmptyState(
              title: 'Profile unavailable',
              message: 'Your profile is not available right now.',
            )
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  _profileCard(_profile!),
                  const SizedBox(height: AppSpacing.lg),
                  _sectionCard(
                    title: 'Personal details',
                    children: [
                      _DetailRow(label: 'Full name', value: _profile!.fullName),
                      _DetailRow(
                        label: 'Customer number',
                        value: _profile!.customerNumber,
                      ),
                      _DetailRow(label: 'Phone', value: _profile!.phone),
                      _DetailRow(
                        label: 'Email',
                        value: _profile!.email ?? 'Not provided',
                      ),
                      _DetailRow(
                        label: 'Address',
                        value: _profile!.address ?? 'Not provided',
                      ),
                      _DetailRow(
                        label: 'Occupation',
                        value: _profile!.occupation ?? 'Not provided',
                      ),
                      _DetailRow(
                        label: 'Monthly income',
                        value:
                            _profile!.monthlyIncome?.toStringAsFixed(2) ??
                            'Not provided',
                      ),
                      _DetailRow(
                        label: 'Date of birth',
                        value: _profile!.dateOfBirth ?? 'Not provided',
                      ),
                      _DetailRow(
                        label: 'Gender',
                        value: _genderLabel(_profile!.gender),
                      ),
                      _DetailRow(
                        label: 'Branch',
                        value: [_profile!.branchName, _profile!.branchCode]
                            .whereType<String>()
                            .where((part) => part.isNotEmpty)
                            .join(' · '),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _sectionCard(
                    title: 'Account',
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.folder_open_outlined),
                        title: const LocalizedText('KYC documents'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.documents),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.history),
                        title: const LocalizedText('Login history'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.loginHistory),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Badge(
                          isLabelVisible: unreadNotifications > 0,
                          label: LocalizedText(
                            unreadNotifications > 99
                                ? '99+'
                                : '$unreadNotifications',
                          ),
                          child: const Icon(Icons.notifications_outlined),
                        ),
                        title: const LocalizedText('Notifications'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.support_agent_outlined),
                        title: const LocalizedText('Contact support'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.support),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const LocalizedText('Privacy and your data'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.privacyPolicy),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _profileCard(CustomerProfile profile) {
    final photo = _pendingPhoto;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            _ProfileAvatar(profile: profile, pendingPhoto: photo),
            const SizedBox(height: AppSpacing.md),
            LocalizedText(
              profile.fullName.isEmpty ? 'Your account' : profile.fullName,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            LocalizedText(profile.customerNumber),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _isUploadingPhoto
                      ? null
                      : () => _choosePhoto(useCamera: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const LocalizedText('Choose photo'),
                ),
                OutlinedButton.icon(
                  onPressed: _isUploadingPhoto
                      ? null
                      : () => _choosePhoto(useCamera: true),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const LocalizedText('Take photo'),
                ),
              ],
            ),
            if (photo != null) ...[
              const SizedBox(height: AppSpacing.sm),
              LocalizedText(
                '${photo.name} · ${_formatBytes(photo.sizeInBytes)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: _isUploadingPhoto ? null : _uploadPhoto,
                icon: _isUploadingPhoto
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload_outlined),
                label: LocalizedText(
                  _isUploadingPhoto ? 'Uploading...' : 'Save photo',
                ),
              ),
              TextButton(
                onPressed: _isUploadingPhoto
                    ? null
                    : () => setState(() => _pendingPhoto = null),
                child: const LocalizedText('Cancel'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LocalizedText(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...children,
          ],
        ),
      ),
    );
  }
}

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({
    required this.accountApi,
    required this.profile,
    super.key,
  });

  final CustomerAccountApi accountApi;
  final CustomerProfile profile;

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _occupation;
  late final TextEditingController _monthlyIncome;
  late final TextEditingController _dateOfBirth;
  final _otp = TextEditingController();
  String? _gender;
  String? _pendingPhone;
  String? _phoneHint;
  bool _isSaving = false;
  bool _isSendingOtp = false;
  bool _isVerifyingPhone = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: widget.profile.email ?? '');
    _phone = TextEditingController(text: widget.profile.phone);
    _address = TextEditingController(text: widget.profile.address ?? '');
    _occupation = TextEditingController(text: widget.profile.occupation ?? '');
    _monthlyIncome = TextEditingController(
      text: widget.profile.monthlyIncome?.toStringAsFixed(2) ?? '',
    );
    _dateOfBirth = TextEditingController(
      text: widget.profile.dateOfBirth ?? '',
    );
    _gender = widget.profile.gender;
  }

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _occupation.dispose();
    _monthlyIncome.dispose();
    _dateOfBirth.dispose();
    _otp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
      _fieldErrors = {};
    });
    try {
      final updated = await widget.accountApi.updateProfile({
        'email': _email.text.trim(),
        'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
        'occupation': _occupation.text.trim().isEmpty
            ? null
            : _occupation.text.trim(),
        'monthly_income': _monthlyIncome.text.trim().isEmpty
            ? '0'
            : _monthlyIncome.text.trim(),
        'date_of_birth': _dateOfBirth.text.trim().isEmpty
            ? null
            : _dateOfBirth.text.trim(),
        'gender': _gender,
      });
      if (mounted) context.pop(updated);
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = exception.message;
          _fieldErrors = _firstFieldErrors(exception.validationErrors);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to update your profile. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _startPhoneChange() async {
    final phone = _phone.text.trim();
    if (phone.isEmpty || phone == widget.profile.phone) {
      setState(() => _error = 'Enter a different phone number first.');
      return;
    }
    setState(() {
      _isSendingOtp = true;
      _error = null;
      _phoneHint = null;
    });
    try {
      final challenge = await widget.accountApi.startPhoneChange(phone);
      if (!mounted) return;
      setState(() {
        _pendingPhone = phone;
        _phoneHint =
            'Enter the code sent to ${challenge.maskedPhone}. It expires in ${challenge.expiresIn ~/ 60} minutes.';
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = exception.message;
          _fieldErrors = _firstFieldErrors(exception.validationErrors);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to send the verification code.');
      }
    } finally {
      if (mounted) setState(() => _isSendingOtp = false);
    }
  }

  Future<void> _verifyPhoneChange() async {
    final phone = _pendingPhone;
    if (phone == null) return;
    setState(() {
      _isVerifyingPhone = true;
      _error = null;
    });
    try {
      final updated = await widget.accountApi.verifyPhoneChange(
        phone: phone,
        otp: _otp.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _phone.text = updated.phone;
        _pendingPhone = null;
        _phoneHint = 'Phone number verified and updated.';
        _otp.clear();
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = exception.message;
          _fieldErrors = _firstFieldErrors(exception.validationErrors);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to verify this phone number.');
      }
    } finally {
      if (mounted) setState(() => _isVerifyingPhone = false);
    }
  }

  Future<void> _selectDateOfBirth() async {
    final today = DateTime.now();
    final current = DateTime.tryParse(_dateOfBirth.text);
    final value = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(today.year - 25),
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (value != null) {
      _dateOfBirth.text =
          '${value.year.toString().padLeft(4, '0')}-'
          '${value.month.toString().padLeft(2, '0')}-'
          '${value.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LocalizedText(
                      'Update contact details',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Phone number'),
                        helperText: AppStrings.of(
                          context,
                        ).text('A code will be sent to verify a new number.'),
                      ).copyWith(errorText: _fieldErrors['phone']),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: _isSendingOtp ? null : _startPhoneChange,
                      child: LocalizedText(
                        _isSendingOtp
                            ? 'Sending code...'
                            : 'Verify phone change',
                      ),
                    ),
                    if (_pendingPhone != null) ...[
                      TextFormField(
                        controller: _otp,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: AppStrings.of(context)
                              .text('SMS verification code'),
                        ).copyWith(errorText: _fieldErrors['otp']),
                      ),
                      FilledButton(
                        onPressed: _isVerifyingPhone
                            ? null
                            : _verifyPhoneChange,
                        child: LocalizedText(
                          _isVerifyingPhone ? 'Verifying...' : 'Confirm phone',
                        ),
                      ),
                    ],
                    if (_phoneHint != null) LocalizedText(_phoneHint!),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Email address',
                      controller: _email,
                      errorText: _fieldErrors['email'],
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(email)) {
                          return AppStrings.of(context)
                              .text('Enter a valid email address.');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _address,
                      maxLines: 3,
                      maxLength: 2000,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Address'),
                        errorText: _fieldErrors['address'],
                      ),
                    ),
                    TextFormField(
                      controller: _occupation,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Occupation'),
                        errorText: _fieldErrors['occupation'],
                      ),
                    ),
                    TextFormField(
                      controller: _monthlyIncome,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context)
                            .text('Monthly income'),
                        errorText: _fieldErrors['monthly_income'],
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        return RegExp(r'^\d{1,13}(?:\.\d{1,2})?$')
                                .hasMatch(value.trim())
                            ? null
                            : AppStrings.of(context).text(
                                'Enter a non-negative amount with up to two decimals.',
                              );
                      },
                    ),
                    TextFormField(
                      controller: _dateOfBirth,
                      readOnly: true,
                      onTap: _selectDateOfBirth,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Date of birth'),
                        suffixIcon: const Icon(Icons.calendar_month_outlined),
                        errorText: _fieldErrors['date_of_birth'],
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      decoration: InputDecoration(
                        labelText: AppStrings.of(context).text('Gender'),
                        errorText: _fieldErrors['gender'],
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'male',
                          child: LocalizedText('Male'),
                        ),
                        DropdownMenuItem(
                          value: 'female',
                          child: LocalizedText('Female'),
                        ),
                        DropdownMenuItem(
                          value: 'other',
                          child: LocalizedText('Other'),
                        ),
                      ],
                      onChanged: (value) => setState(() => _gender = value),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      LocalizedText(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const LocalizedText('Save changes'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Map<String, String> _firstFieldErrors(Map<String, List<String>> errors) {
  return {
    for (final entry in errors.entries)
      if (entry.value.isNotEmpty) entry.key: entry.value.first,
  };
}

class LoginHistoryPage extends StatefulWidget {
  const LoginHistoryPage({required this.accountApi, super.key});

  final CustomerAccountApi accountApi;

  @override
  State<LoginHistoryPage> createState() => _LoginHistoryPageState();
}

class _LoginHistoryPageState extends State<LoginHistoryPage> {
  final _items = <LoginHistoryItem>[];
  int _page = 1;
  bool _hasMore = true;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPage(reset: true);
  }

  Future<void> _loadPage({required bool reset}) async {
    if (_isLoadingMore) return;
    setState(() {
      if (reset) {
        _isLoading = true;
        _error = null;
      } else {
        _isLoadingMore = true;
      }
    });
    try {
      final result = await widget.accountApi.getLoginHistory(
        page: reset ? 1 : _page + 1,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _items.clear();
        _items.addAll(result.items);
        _page = result.currentPage;
        _hasMore = result.hasMore;
        _error = null;
      });
    } on ApiException catch (exception) {
      if (mounted) setState(() => _error = exception.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Unable to load login history. Please try again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const LocalizedText('Login history')),
      body: _isLoading && _items.isEmpty
          ? const AppLoadingState(message: 'Loading login history...')
          : _error != null && _items.isEmpty
          ? AppErrorState(
              message: _error!,
              onRetry: () {
                _loadPage(reset: true);
              },
            )
          : RefreshIndicator(
              onRefresh: () => _loadPage(reset: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  if (_items.isEmpty)
                    const SizedBox(
                      height: 280,
                      child: AppEmptyState(
                        title: 'No sign-in activity',
                        message: 'New account activity will appear here.',
                        icon: Icons.history,
                      ),
                    ),
                  for (final item in _items)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.security_outlined),
                        ),
                        title: LocalizedText(_eventLabel(item.event)),
                        subtitle: LocalizedText(
                          _formatTimestamp(item.createdAt),
                        ),
                      ),
                    ),
                  if (_error != null && _items.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: LocalizedText(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_hasMore)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.md),
                      child: OutlinedButton(
                        onPressed: _isLoadingMore
                            ? null
                            : () => _loadPage(reset: false),
                        child: _isLoadingMore
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const LocalizedText('Load more'),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: LocalizedText(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: LocalizedText(value.isEmpty ? 'Not available' : value),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile, required this.pendingPhoto});

  final CustomerProfile profile;
  final PickedMedia? pendingPhoto;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: 46,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: LocalizedText(
        profile.fullName.isEmpty
            ? 'FB'
            : profile.fullName
                  .trim()
                  .split(RegExp(r'\s+'))
                  .take(2)
                  .map((part) => part.isEmpty ? '' : part[0].toUpperCase())
                  .join(),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );

    if (pendingPhoto != null) {
      return ClipOval(
        child: Image.memory(
          pendingPhoto!.bytes,
          width: 92,
          height: 92,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback,
        ),
      );
    }
    final photoUrl = profile.photoUrl;
    if (photoUrl == null) return fallback;
    return ClipOval(
      child: Image.network(
        photoUrl,
        width: 92,
        height: 92,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}

String _eventLabel(String event) {
  final words = event.replaceAll('_', ' ').replaceAll('-', ' ').trim();
  if (words.isEmpty) return 'Account activity';
  return words[0].toUpperCase() + words.substring(1);
}

String _genderLabel(String? value) {
  return switch (value) {
    'male' => 'Male',
    'female' => 'Female',
    'other' => 'Other',
    _ => 'Not provided',
  };
}

String _formatTimestamp(DateTime? value) {
  if (value == null) return 'Date unavailable';
  final local = value.toLocal();
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${local.year}-${twoDigits(local.month)}-${twoDigits(local.day)} '
      '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
}

String _formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
