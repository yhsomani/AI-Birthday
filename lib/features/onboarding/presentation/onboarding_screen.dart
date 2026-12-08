import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_birthday/app/providers.dart';
import 'package:ai_birthday/app/router.dart';
import 'package:ai_birthday/shared/design_system/design_system.dart';

/// Guided 3-page First-Run Onboarding Flow.
///
/// Introduces the 5-step loop (Remember -> Prepare -> Personalize -> Review -> Send),
/// establishes the local-first privacy promise, and offers on-ramps to add
/// birthdays or learn about optional reminders.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _saveFailed = false;

  static const int _totalPages = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    HapticFeedback.lightImpact();
    if (!await _saveCompletion()) return;
    _navigateAfterCompletion(null);
  }

  Future<void> _finishTo(String destination) async {
    HapticFeedback.lightImpact();
    if (!await _saveCompletion()) return;
    _navigateAfterCompletion(destination);
  }

  void _navigateAfterCompletion(String? destination) {
    if (!mounted) return;
    if (destination != null) {
      context.go(AppRoutes.people);
      if (destination != AppRoutes.people) {
        context.push(destination);
      }
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dashboard);
    }
  }

  Future<bool> _saveCompletion() async {
    try {
      await ref.read(credentialStorageProvider).setCompletedOnboarding(true);
      ref.read(onboardingGateProvider).markSessionCompleted();
      if (mounted && _saveFailed) {
        setState(() => _saveFailed = false);
      }
      return true;
    } catch (error, stackTrace) {
      ref
          .read(loggerProvider)
          .warning(
            'onboarding',
            'Could not save onboarding completion.',
            error: error,
            stackTrace: stackTrace,
          );
      if (widget.isReplay) {
        ref.read(onboardingGateProvider).markSessionCompleted();
        return true;
      }
      if (mounted) {
        setState(() => _saveFailed = true);
        final l10n = context.l10n;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.onboardingSaveError)));
      }
      return false;
    }
  }

  void _continueBypassingSave() {
    HapticFeedback.lightImpact();
    ref.read(onboardingGateProvider).markSessionCompleted();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    _navigateAfterCompletion(null);
  }

  void _nextPage(bool disableAnimations) {
    HapticFeedback.lightImpact();
    if (_currentPage < _totalPages - 1) {
      if (disableAnimations) {
        _pageController.jumpToPage(_currentPage + 1);
      } else {
        _pageController.nextPage(
          duration: AppDuration.base,
          curve: Curves.easeInOut,
        );
      }
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final l10n = context.l10n;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final lastPage = _currentPage == _totalPages - 1;

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.cake_rounded,
                      color: palette.onPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Birthday Autopilot',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: AppTypography.displayFont,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_currentPage < _totalPages - 1)
                    TextButton(
                      onPressed: _finishOnboarding,
                      child: Text(l10n.onboardingSkip),
                    )
                  else
                    _stepBadge(context, _currentPage + 1),
                ],
              ),
            ),
            if (_saveFailed)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Semantics(
                  liveRegion: true,
                  child: EditorialCard(
                    backgroundColor: palette.warningContainer,
                    borderColor: palette.warning,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.commonErrorTitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: palette.onWarningContainer,
                          ),
                        ),
                        TextButton(
                          onPressed: _continueBypassingSave,
                          child: Text(l10n.commonContinueAnyway),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  _buildWelcomePage(context),
                  _buildAddBirthdaysPage(context),
                  _buildRemindersPage(context),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: AppResponsiveContainer(
                child: Row(
                  children: [
                    Semantics(
                      label: l10n.onboardingPageIndicatorSemantics(
                        _currentPage + 1,
                        _totalPages,
                      ),
                      child: ExcludeSemantics(
                        child: Row(
                          children: List.generate(
                            _totalPages,
                            (index) => AnimatedContainer(
                              duration: disableAnimations
                                  ? Duration.zero
                                  : AppDuration.fast,
                              margin: const EdgeInsets.only(right: 7),
                              width: _currentPage == index ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? palette.primary
                                    : palette.border,
                                borderRadius: AppRadius.roundedPill,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () => _nextPage(disableAnimations),
                      icon: Icon(
                        lastPage
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                      label: Text(
                        lastPage
                            ? l10n.onboardingGetStarted
                            : l10n.onboardingNext,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBadge(BuildContext context, int step) {
    final palette = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceAlt,
        borderRadius: AppRadius.roundedPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          'Step $step of $_totalPages',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: palette.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomePage(BuildContext context) {
    final palette = context.colors;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: AppResponsiveContainer(
          maxWidth: 448,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Never miss a birthday that matters.',
                style: textTheme.headlineMedium?.copyWith(
                  fontFamily: AppTypography.displayFont,
                  fontSize: 30,
                  height: 1.2,
                  letterSpacing: -0.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.onboardingPage1Loop,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              _buildCompatibilityCard(context),
              const SizedBox(height: 16),
              EditorialCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.verified_user_outlined, color: palette.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Private by default',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Birthday records stay on this phone. You review every message before choosing where to send it.',
                            style: textTheme.bodySmall?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildCompatibilityCard(BuildContext context) {
    final palette = context.colors;
    final textTheme = Theme.of(context).textTheme;
    const checks = <(IconData, String, String)>[
      (Icons.sim_card_outlined, 'SIM & carrier telephony', 'Check on device'),
      (Icons.shop_outlined, 'Google Play services', 'Check on device'),
      (
        Icons.battery_saver_outlined,
        'Battery / Doze settings',
        'Check on device',
      ),
      (
        Icons.phonelink_erase_outlined,
        'Unused-app hibernation',
        'Check on device',
      ),
      (
        Icons.wifi_tethering_outlined,
        'Background data & standby',
        'Check on device',
      ),
    ];
    return EditorialCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.phone_android_rounded,
                color: palette.primary,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Device readiness', style: textTheme.titleMedium),
                    Text(
                      'Android compatibility is checked before setup.',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: 8),
          for (final (icon, label, state) in checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: palette.textSecondary),
                  const SizedBox(width: 9),
                  Expanded(child: Text(label, style: textTheme.bodySmall)),
                  Text(
                    state,
                    style: textTheme.labelSmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Divider(color: palette.border, height: 1),
          const SizedBox(height: 8),
          Text(
            'Device checks are not available in this welcome preview.',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildAddBirthdaysPage(BuildContext context) {
    final palette = context.colors;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xl,
          vertical: AppSpace.lg,
        ),
        child: AppResponsiveContainer(
          maxWidth: 560,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: palette.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.people_alt_rounded,
                  size: 40,
                  color: palette.success,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(
                l10n.onboardingPage2Title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.onboardingPage2Subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpace.xxl),
              EditorialCard(
                onTap: () => _finishTo(AppRoutes.peopleAdd),
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Row(
                  children: [
                    Icon(Icons.person_add_rounded, color: palette.primary),
                    const SizedBox(width: AppSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.onboardingAddManualTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            l10n.onboardingAddManualSubtitle,
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: AppIconSize.sm,
                      color: palette.textSecondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.md),
              EditorialCard(
                onTap: () => _finishTo(AppRoutes.people),
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Row(
                  children: [
                    Icon(Icons.contact_phone_rounded, color: palette.success),
                    const SizedBox(width: AppSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.onboardingImportContactsTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            l10n.onboardingImportContactsSubtitle,
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: AppIconSize.sm,
                      color: palette.textSecondary,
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

  Widget _buildRemindersPage(BuildContext context) {
    final palette = context.colors;
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xl,
          vertical: AppSpace.lg,
        ),
        child: AppResponsiveContainer(
          maxWidth: 560,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: palette.warningContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  size: 40,
                  color: palette.onWarningContainer,
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(
                l10n.onboardingPage3Title,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.onboardingPage3Subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpace.xxl),
              _buildReminderTimelineStep(
                context,
                days: l10n.onboardingTimeline7Days,
                label: l10n.onboardingTimeline7DaysDesc,
              ),
              const SizedBox(height: AppSpace.md),
              _buildReminderTimelineStep(
                context,
                days: l10n.onboardingTimeline2Days,
                label: l10n.onboardingTimeline2DaysDesc,
              ),
              const SizedBox(height: AppSpace.md),
              _buildReminderTimelineStep(
                context,
                days: l10n.onboardingTimelineToday,
                label: l10n.onboardingTimelineTodayDesc,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderTimelineStep(
    BuildContext context, {
    required String days,
    required String label,
  }) {
    final palette = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: palette.primaryContainer,
            borderRadius: AppRadius.roundedSm,
          ),
          child: Text(
            days,
            style: textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: palette.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
      ],
    );
  }

  Widget _buildFeatureRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    final palette = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: palette.primary),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControls(BuildContext context, bool disableAnimations) {
    final palette = context.colors;
    final l10n = context.l10n;
    final isLastPage = _currentPage == _totalPages - 1;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.lg,
        AppSpace.xl,
        AppSpace.xl,
      ),
      child: AppResponsiveContainer(
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.md,
            runSpacing: AppSpace.md,
            children: [
              Semantics(
                label: l10n.onboardingPageIndicatorSemantics(
                  _currentPage + 1,
                  _totalPages,
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      _totalPages,
                      (index) => AnimatedContainer(
                        duration: disableAnimations
                            ? Duration.zero
                            : AppDuration.fast,
                        margin: const EdgeInsets.only(right: AppSpace.sm),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? palette.primary
                              : palette.border,
                          borderRadius: AppRadius.roundedSm,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _nextPage(disableAnimations),
                icon: Icon(
                  isLastPage ? Icons.check : Icons.arrow_forward,
                  size: 18,
                ),
                label: Text(
                  isLastPage ? l10n.onboardingGetStarted : l10n.onboardingNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
