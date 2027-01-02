/// Command Center Dashboard for AI-Birthday (legacy SSOT §15 (PRODUCT.md §16.7)).
///
/// Designed to eliminate generic AI/SaaS templates: no gradients, no arbitrary
/// pill-shaped badges, no repetitive card soup. Above the fold clearly establishes
/// What, Who, Why, and Next.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:ai_birthday/features/people/domain/models/relationship.dart';
import 'package:ai_birthday/app/providers.dart';
import 'package:ai_birthday/features/birthdays/domain/models/birthday.dart';
import 'package:ai_birthday/features/people/domain/models/person.dart';
import 'package:ai_birthday/shared/design_system/design_system.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birthdaysAsync = ref.watch(birthdaysStreamProvider);
    final peopleAsync = ref.watch(peopleStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: RefreshIndicator(
        semanticsLabel: 'Refresh birthdays',
        onRefresh: () => _refreshDashboard(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Collapsing command-center header: the large title shrinks into a
            // pinned toolbar as the feed scrolls, instead of eating vertical
            // space forever (dashboard sliver refactor).
            SliverAppBar.large(
              pinned: true,
              // Default M3 two-state styling is used: headlineMedium while the
              // header is expanded, titleLarge once it shrinks into the pinned
              // toolbar (no style params — setting any would freeze both states
              // to one size in this Flutter).
              title: const Text('Birthday Autopilot'),
              actions: [
                const SettingsActionButton(),
                IconButton(
                  icon: const Icon(Icons.person_add_outlined),
                  tooltip: 'Add Birthday Contact',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/people/add');
                  },
                ),
              ],
            ),
            birthdaysAsync.when(
              data: (birthdays) {
                return peopleAsync.when(
                  loading: () => const SliverFillRemaining(
                    child: Center(child: EditorialSkeletonList(itemCount: 4)),
                  ),
                  error: (err, stack) => SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load contacts',
                      message: 'Your birthday data is safe.',
                      action: TextButton.icon(
                        onPressed: () => ref.invalidate(peopleStreamProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ),
                  ),
                  data: (people) {
                    final peopleMap = {for (final p in people) p.id: p};
                    final now = DateTime.now();

                    // Categorize birthdays
                    final todayBirthdays = <Birthday>[];
                    final upcomingBirthdays = <Birthday>[];
                    final actionNeededBirthdays = <Birthday>[];

                    // ⚡ Bolt: Partition celebrateToday during the single pass to avoid O(M*N) nested .where() and .contains() iterations later
                    final celebrateToday = <Birthday>[];

                    for (final b in birthdays) {
                      final person = peopleMap[b.personId];
                      if (person == null) continue;
                      if (person.isLeapDayBirthday &&
                          person.leapDayResolution == null) {
                        continue;
                      }
                      final days = b.daysUntil(now);
                      if (days == 0) {
                        todayBirthdays.add(b);
                        if (b.status != BirthdayStatus.completed) {
                          actionNeededBirthdays.add(b);
                        } else {
                          // A person who needs action appears once, under Action Needed,
                          // not again in Today's Birthdays (dashboard duplicate fix).
                          // ⚡ Bolt: Partition completed todays directly to avoid O(M*N) .contains filter
                          celebrateToday.add(b);
                        }
                      } else if (days > 0 && days <= 7) {
                        upcomingBirthdays.add(b);
                        if (b.status == BirthdayStatus.reminderDue ||
                            b.status == BirthdayStatus.messageNotPrepared ||
                            b.status == BirthdayStatus.messageDrafted ||
                            // A handed-off birthday awaiting the user's confirmation
                            // stays actionable inside the 1-7d window (audit 03 AC2).
                            b.status == BirthdayStatus.handedOff ||
                            b.status == BirthdayStatus.failed) {
                          actionNeededBirthdays.add(b);
                        }
                      } else if (days > 7 && days <= 30) {
                        upcomingBirthdays.add(b);
                      }
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        AppSpacing.bottomClearance,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: AppResponsiveContainer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. Above-The-Fold Command Center Summary (What / Why / Next)
                              _buildCommandHeader(
                                context,
                                todayCount: todayBirthdays.length,
                                actionNeededCount: actionNeededBirthdays.length,
                                totalTracked: people.length,
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // 2. Action Needed Section (High-Intent Next Steps)
                              if (actionNeededBirthdays.isNotEmpty) ...[
                                AppSectionHeader(
                                  title: 'Action Needed',
                                  count: actionNeededBirthdays.length,
                                  isAccent: true,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                ...actionNeededBirthdays.map((b) {
                                  final person = peopleMap[b.personId]!;
                                  return _buildActionCard(
                                    context,
                                    ref,
                                    b,
                                    person,
                                  );
                                }),
                                const SizedBox(height: AppSpacing.lg),
                              ],

                              // 3. Today's Celebrations Section
                              if (celebrateToday.isNotEmpty) ...[
                                AppSectionHeader(
                                  title: "Today's Birthdays",
                                  count: celebrateToday.length,
                                  isAccent: true,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                ...celebrateToday.map((b) {
                                  final person = peopleMap[b.personId]!;
                                  return _buildCelebrationCard(
                                    context,
                                    ref,
                                    b,
                                    person,
                                    isToday: true,
                                  );
                                }),
                                const SizedBox(height: AppSpacing.lg),
                              ],

                              // 4. Upcoming Timeline Section
                              AppSectionHeader(
                                title: 'Upcoming Birthdays',
                                count: upcomingBirthdays.length,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              if (upcomingBirthdays.isEmpty)
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.xl,
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.event_available_outlined,
                                          size: 32,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        Text(
                                          'No birthdays in the next 30 days',
                                          style: theme.textTheme.titleMedium,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          'Your full calendar is still available, or review your people if a birthday is missing.',
                                          style: TextStyle(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: AppSpacing.md),
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              context.go('/calendar'),
                                          icon: const Icon(
                                            Icons.calendar_month_outlined,
                                          ),
                                          label: const Text('Open calendar'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              context.go('/people'),
                                          child: const Text('Review people'),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                ...upcomingBirthdays.take(5).map((b) {
                                  final person = peopleMap[b.personId]!;
                                  return _buildCelebrationCard(
                                    context,
                                    ref,
                                    b,
                                    person,
                                    isToday: false,
                                  );
                                }),
                              if (upcomingBirthdays.length > 5)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => context.go('/calendar'),
                                    icon: const Icon(
                                      Icons.calendar_month_outlined,
                                    ),
                                    label: const Text('See all birthdays'),
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.lg),

                              // 5. Quick Actions Bar
                              _buildQuickActions(context),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(child: EditorialSkeletonList(itemCount: 4)),
              ),
              error: (err, _) => SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: 'Could not load birthdays',
                  message: 'Your saved data has not been deleted.',
                  action: TextButton.icon(
                    onPressed: () => ref.invalidate(birthdaysStreamProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshDashboard(WidgetRef ref) async {
    ref.invalidate(birthdaysStreamProvider);
    ref.invalidate(peopleStreamProvider);
    try {
      await Future.wait<Object?>([
        ref.read(birthdaysStreamProvider.future),
        ref.read(peopleStreamProvider.future),
      ]);
    } catch (_) {
      // The existing AsyncValue error states surface refresh failures.
    }
  }

  /// Structural Command Header establishing What, Who, and Why with crisp editorial styling.
  Widget _buildCommandHeader(
    BuildContext context, {
    required int todayCount,
    required int actionNeededCount,
    required int totalTracked,
  }) {
    final theme = Theme.of(context);
    final dateFormatted = DateFormat.yMMMMd().format(DateTime.now());

    return EditorialCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                dateFormatted.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: context.colors.primary,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                '$totalTracked Tracked',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            totalTracked == 0
                ? "Let's add your first birthday"
                : todayCount > 0
                ? '$todayCount ${todayCount == 1 ? 'Birthday' : 'Birthdays'} Today'
                : 'All Celebrations On Track',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            totalTracked == 0
                ? 'Add friends and family to keep their birthdays in one place and prepare personal greetings when you are ready.'
                : actionNeededCount > 0
                ? '$actionNeededCount greeting ${actionNeededCount == 1 ? 'requires' : 'require'} review before sending.'
                : 'No urgent actions needed. You can prepare a greeting whenever you are ready.',
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (totalTracked == 0) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/people/add');
                  },
                  icon: const Icon(Icons.person_add, size: 16),
                  label: const Text('Add Birthday'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    // Tab-switch to People (like Quick Actions) — pushing a
                    // shell branch would stack a second shell instance.
                    context.go('/people');
                  },
                  icon: const Icon(Icons.contacts_outlined, size: 16),
                  label: const Text('Import Contacts'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// High-priority card clearly establishing Who, Why, and Next action.
  Widget _buildActionCard(
    BuildContext context,
    WidgetRef ref,
    Birthday birthday,
    Person person,
  ) {
    final now = DateTime.now();
    final days = birthday.daysUntil(now);
    final isToday = days == 0;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.colors.primaryContainer,
                  foregroundColor: context.colors.onPrimaryContainer,
                  child: Text(
                    person.name.isNotEmpty ? person.name[0].toUpperCase() : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isToday
                            ? 'Birthday is today.'
                            : 'Birthday in $days ${days == 1 ? 'day' : 'days'} (${DateFormat.MMMd().format(birthday.date)})',
                        style: TextStyle(
                          fontSize: 13,
                          color: isToday
                              ? context.colors.primary
                              : context.colors.textSecondary,
                          fontWeight: isToday
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                CountdownChip(
                  daysUntil: days,
                  isToday: isToday,
                  customLabel: birthday.status.displayName,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale = MediaQuery.textScalerOf(context).scale(1.0);
                final stacked = constraints.maxWidth < 430 || textScale >= 1.15;
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Channel: ${person.preferredDeliveryChannel.displayName}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (person.phoneNumber == null ||
                        person.phoneNumber!.trim().isEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'No phone number',
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.tertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                );
                final action = FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/message-studio/${birthday.id}');
                  },
                  icon: Icon(_actionButtonIcon(birthday.status), size: 16),
                  label: Text(_actionButtonLabel(birthday.status, person)),
                );
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      details,
                      const SizedBox(height: AppSpacing.sm),
                      action,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: details),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: action),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _actionButtonIcon(BirthdayStatus status) {
    return switch (status) {
      BirthdayStatus.messageNotPrepared => Icons.edit_note_rounded,
      BirthdayStatus.messageDrafted => Icons.rate_review_outlined,
      BirthdayStatus.messageReviewed ||
      BirthdayStatus.readyForDelivery => Icons.send_rounded,
      BirthdayStatus.handedOff => Icons.check_circle_outline,
      _ => Icons.arrow_forward,
    };
  }

  String _actionButtonLabel(BirthdayStatus status, Person person) {
    return switch (status) {
      BirthdayStatus.messageNotPrepared => 'Draft Greeting',
      BirthdayStatus.messageDrafted => 'Review Draft',
      BirthdayStatus.messageReviewed || BirthdayStatus.readyForDelivery =>
        'Send via ${person.preferredDeliveryChannel.displayName}',
      BirthdayStatus.handedOff => 'Confirm Sent',
      _ => 'Review & Send',
    };
  }

  Widget _buildCelebrationCard(
    BuildContext context,
    WidgetRef ref,
    Birthday birthday,
    Person person, {
    required bool isToday,
  }) {
    final now = DateTime.now();
    final days = birthday.daysUntil(now);
    final subtitle =
        '${relationshipCardLabel(person.relationship, person.relationshipCloseness)} • ${DateFormat.MMMd().format(birthday.date)}';

    return CelebrationCard(
      name: person.name,
      subtitle: subtitle,
      daysUntil: days,
      isToday: isToday,
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/message-studio/${birthday.id}');
      },
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'QUICK ACTIONS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/people/add');
                  },
                  icon: const Icon(Icons.person_add_outlined, size: 18),
                  label: const Text('Add Birthday'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.go('/people');
                  },
                  icon: const Icon(Icons.people_outline, size: 18),
                  label: const Text('View People'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/settings');
                  },
                  icon: const Icon(Icons.tune_outlined, size: 18),
                  label: const Text('App Settings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
