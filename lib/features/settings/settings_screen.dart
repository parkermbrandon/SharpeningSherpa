import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/components/ss_list_card.dart';
import '../../design_system/components/ss_status_pill.dart';
import '../../design_system/tokens.dart';
import '../../routing/app_router.dart';
import '../../services/ble/ble_providers.dart';
import '../../services/ble/ble_service.dart';
import 'settings_state.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: SsColors.bgApp,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              SsSpacing.s5_5, 12, SsSpacing.s5_5, 32),
          children: [
            const SsKicker('Account'),
            const SizedBox(height: 6),
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: SsFontSize.h1Lg,
                fontWeight: FontWeight.w600,
                color: SsColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            const _ProfileCard(),
            const SizedBox(height: 14),
            const _DeviceCard(),
            const SizedBox(height: 22),
            _Group(
              title: 'Sharpening',
              rows: [
                _SelectRow(
                  label: 'Units',
                  value: s.units == SsUnits.degrees ? 'Degrees' : 'Gradians',
                  onTap: () => _comingSoon(context, 'Units picker'),
                ),
                _ToggleRow(
                  label: 'Audio cues',
                  value: s.audioCues,
                  onChanged: ctrl.setAudioCues,
                ),
                _SelectRow(
                  label: 'Haptics',
                  value: _hapticLabel(s.haptic),
                  onTap: () => _comingSoon(context, 'Haptics picker'),
                ),
                _SliderRow(
                  label: 'LED brightness',
                  value: s.ledBrightness,
                  onChanged: ctrl.setLedBrightness,
                ),
                _ToggleRow(
                  label: 'Keep screen awake',
                  value: s.keepAwake,
                  onChanged: ctrl.setKeepAwake,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'Reminders',
              rows: [
                _ToggleRow(
                  label: 'Touch-up reminders',
                  value: s.touchupReminders,
                  onChanged: ctrl.setTouchupReminders,
                ),
                _ToggleRow(
                  label: 'Weekly recap',
                  value: s.weeklyRecap,
                  onChanged: ctrl.setWeeklyRecap,
                ),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'Data',
              rows: [
                _NavRow(label: 'Export', onTap: () => _comingSoon(context, 'Data export')),
                _NavRow(label: 'Apple Health', onTap: () => _comingSoon(context, 'Health integration')),
                _NavRow(label: 'Backup', onTap: () => _comingSoon(context, 'Backup')),
              ],
            ),
            const SizedBox(height: 22),
            _Group(
              title: 'About',
              rows: [
                _NavRow(label: 'Help', onTap: () => _comingSoon(context, 'Help')),
                _NavRow(label: 'Feedback', onTap: () => _comingSoon(context, 'Feedback')),
                _NavRow(label: 'Privacy', onTap: () => _comingSoon(context, 'Privacy')),
                _NavRow(label: 'Firmware update', onTap: () => _comingSoon(context, 'Firmware update')),
              ],
            ),
            const SizedBox(height: 28),
            const Center(
              child: Text(
                'Sharpening Sherpa · v1.0.0 (1)',
                style: TextStyle(
                  fontSize: SsFontSize.caption,
                  color: SsColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hapticLabel(SsHapticIntensity h) => switch (h) {
        SsHapticIntensity.off => 'Off',
        SsHapticIntensity.light => 'Light',
        SsHapticIntensity.medium => 'Medium',
        SsHapticIntensity.strong => 'Strong',
      };

  void _comingSoon(BuildContext c, String name) {
    ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(content: Text('$name — coming soon')),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Row(
        children: [
          Container(
            width: SsSpacing.s13,
            height: SsSpacing.s13,
            decoration: const BoxDecoration(
              gradient: SsGradient.steelCard,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Text(
              'BS',
              style: TextStyle(
                fontSize: SsFontSize.body,
                fontWeight: FontWeight.w600,
                color: SsColors.parchment,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You',
                  style: TextStyle(
                    fontSize: SsFontSize.bodyLg,
                    fontWeight: FontWeight.w600,
                    color: SsColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Apprentice · 14 sessions logged',
                  style: TextStyle(
                    fontSize: SsFontSize.caption,
                    color: SsColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SsStatusPill(label: 'L2', tone: SsPillTone.brass),
        ],
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionStateProvider).valueOrNull
        ?? BleConnectionState.disconnected;
    final battery = ref.watch(batteryLevelProvider).valueOrNull;
    final connected = connection == BleConnectionState.connected;

    return SsCard(
      padding: const EdgeInsets.all(SsSpacing.s4_5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: SsColors.steelTint,
                  borderRadius: BorderRadius.circular(SsRadius.md2),
                ),
                child: const Icon(Icons.bluetooth, color: SsColors.steelDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sherpa Mark I',
                      style: TextStyle(
                        fontSize: SsFontSize.body,
                        fontWeight: FontWeight.w600,
                        color: SsColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      connected ? 'Connected' : 'Disconnected',
                      style: TextStyle(
                        fontSize: SsFontSize.caption,
                        color: connected ? SsColors.signalGood : SsColors.signalBad,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                battery == null ? '—' : '$battery%',
                style: TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink2,
                  fontFamily: SsFontFamily.mono,
                  fontFeatures: SsFontFamily.monoFeatures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: SsColors.hairline),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(AppRoutes.recalibrate),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    'Recalibrate device',
                    style: TextStyle(
                      fontSize: SsFontSize.body,
                      color: SsColors.ink,
                    ),
                  ),
                  Spacer(),
                  Icon(Icons.chevron_right, color: SsColors.inkSoft),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SsKicker(title),
        const SizedBox(height: 8),
        SsListCard(children: rows),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                color: SsColors.ink,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: SsColors.parchment,
            activeTrackColor: SsColors.steelDeep,
          ),
        ],
      ),
    );
  }
}

class _SelectRow extends StatelessWidget {
  const _SelectRow({
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink,
                ),
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: SsFontSize.bodySm,
                color: SsColors.inkMuted,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, color: SsColors.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: SsSpacing.s4_5, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: SsFontSize.body,
                  color: SsColors.ink,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: SsColors.inkSoft, size: 20),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: SsFontSize.body,
                color: SsColors.ink,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value,
              onChanged: onChanged,
              activeColor: SsColors.steelDeep,
              inactiveColor: SsColors.hairline2,
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: SsFontSize.caption,
                color: SsColors.inkMuted,
                fontFamily: SsFontFamily.mono,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
