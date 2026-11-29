import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/app_strings.dart';

class AppReleasePolicy {
  const AppReleasePolicy({
    required this.minimumSupportedVersion,
    required this.latestVersion,
    required this.updateRequired,
    required this.updateAvailable,
    required this.updateUrl,
    required this.maintenanceEnabled,
    required this.maintenanceMessageEn,
    required this.maintenanceMessageSw,
  });

  final String minimumSupportedVersion;
  final String latestVersion;
  final bool updateRequired;
  final bool updateAvailable;
  final String? updateUrl;
  final bool maintenanceEnabled;
  final String maintenanceMessageEn;
  final String maintenanceMessageSw;

  factory AppReleasePolicy.fromJson(Map<String, dynamic> json) {
    final min = json['minimum_supported_version'];
    final latest = json['latest_version'];
    if (min is! String || latest is! String) {
      throw const FormatException('Invalid app release policy.');
    }
    return AppReleasePolicy(
      minimumSupportedVersion: min,
      latestVersion: latest,
      updateRequired: json['update_required'] == true,
      updateAvailable: json['update_available'] == true,
      updateUrl: json['update_url'] is String
          ? json['update_url'] as String
          : null,
      maintenanceEnabled: json['maintenance_enabled'] == true,
      maintenanceMessageEn: json['maintenance_message_en'] is String
          ? json['maintenance_message_en'] as String
          : 'The app is temporarily unavailable for maintenance.',
      maintenanceMessageSw: json['maintenance_message_sw'] is String
          ? json['maintenance_message_sw'] as String
          : 'Programu haipatikani kwa muda kwa ajili ya matengenezo.',
    );
  }
}

class AppReleasePolicyController extends ChangeNotifier {
  AppReleasePolicyController({required this.loadPolicy});

  final Future<AppReleasePolicy> Function() loadPolicy;
  AppReleasePolicy? policy;
  bool isLoading = true;
  bool _disposed = false;

  Future<void> check() async {
    try {
      policy = await loadPolicy().timeout(const Duration(seconds: 3));
    } catch (_) {
      // An unavailable policy service must not lock customers out.
      policy = null;
    } finally {
      isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class AppReleasePolicyGate extends StatefulWidget {
  const AppReleasePolicyGate({
    required this.controller,
    required this.child,
    super.key,
  });

  final AppReleasePolicyController controller;
  final Widget child;

  @override
  State<AppReleasePolicyGate> createState() => _AppReleasePolicyGateState();
}

class _AppReleasePolicyGateState extends State<AppReleasePolicyGate> {
  bool _dismissedRecommendation = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final policy = widget.controller.policy;
        if (policy == null) return widget.child;
        if (policy.maintenanceEnabled) {
          final message = Localizations.localeOf(context).languageCode == 'sw'
              ? policy.maintenanceMessageSw
              : policy.maintenanceMessageEn;
          return _PolicyMessage(
            title: 'Maintenance',
            message: message,
            action: 'Try again',
            onAction: widget.controller.check,
          );
        }
        if (policy.updateRequired) {
          return _PolicyMessage(
            title: 'Update required',
            message: 'Install the latest version to continue using the FinanceBase app.',
            action: 'Update app',
            onAction: () async {
              final url = policy.updateUrl;
              if (url != null) await launchUrl(Uri.parse(url));
            },
            actionEnabled: policy.updateUrl != null,
          );
        }
        if (policy.updateAvailable &&
            policy.updateUrl != null &&
            !_dismissedRecommendation) {
          return Column(
            children: [
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: LocalizedText(
                            'A newer app version is available.',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSecondaryContainer,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              launchUrl(Uri.parse(policy.updateUrl!)),
                          child: LocalizedText('Update'),
                        ),
                        IconButton(
                          tooltip: AppStrings.of(context).text('Dismiss'),
                          onPressed: () =>
                              setState(() => _dismissedRecommendation = true),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: widget.child),
            ],
          );
        }
        return widget.child;
      },
    );
  }
}

class _PolicyMessage extends StatelessWidget {
  const _PolicyMessage({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
    this.actionEnabled = true,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;
  final bool actionEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  title == 'Update required'
                      ? Icons.system_update_alt
                      : Icons.build_circle_outlined,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                LocalizedText(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                LocalizedText(message, textAlign: TextAlign.center),
                if (actionEnabled) ...[
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onAction,
                    child: LocalizedText(action),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
