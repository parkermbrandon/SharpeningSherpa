import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../design_system/components/ss_card.dart';
import '../../design_system/components/ss_filter_chip.dart';
import '../../design_system/components/ss_kicker.dart';
import '../../design_system/tokens.dart';
import 'knife_repository.dart';
import 'knives_models.dart';

class AddKnifeScreen extends ConsumerStatefulWidget {
  const AddKnifeScreen({super.key, this.editingKnifeId});

  final String? editingKnifeId;

  @override
  ConsumerState<AddKnifeScreen> createState() => _AddKnifeScreenState();
}

class _AddKnifeScreenState extends ConsumerState<AddKnifeScreen> {
  static const _presets = <double>[12, 15, 17.5, 20, 22, 25, 30];
  static const _angleMin = 5.0;
  static const _angleMax = 40.0;
  static const _angleStep = 0.5;

  final _nameCtrl = TextEditingController();
  final _subCtrl = TextEditingController();
  final _steelCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  double _angle = 15.0;
  BevelType _bevel = BevelType.double;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.editingKnifeId == null) {
      _loaded = true;
    } else {
      _prefill();
    }
    _nameCtrl.addListener(() => setState(() {}));
  }

  Future<void> _prefill() async {
    final repo = ref.read(knifeRepositoryProvider);
    final existing = await repo.getById(widget.editingKnifeId!);
    if (!mounted) return;
    if (existing != null) {
      _nameCtrl.text = existing.name;
      _subCtrl.text = existing.subLabel ?? '';
      _steelCtrl.text = existing.steel ?? '';
      _lengthCtrl.text = existing.lengthInches?.toString() ?? '';
      _notesCtrl.text = existing.notes ?? '';
      _angle = existing.targetAngle;
      _bevel = existing.bevelType;
    }
    setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subCtrl.dispose();
    _steelCtrl.dispose();
    _lengthCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _isValid => _nameCtrl.text.trim().isNotEmpty;
  bool get _editing => widget.editingKnifeId != null;

  Future<void> _save() async {
    if (!_isValid) return;
    final repo = ref.read(knifeRepositoryProvider);
    final id = widget.editingKnifeId ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final existing = _editing ? await repo.getById(id) : null;
    final knife = Knife(
      id: id,
      name: _nameCtrl.text.trim(),
      subLabel: _subCtrl.text.trim().isEmpty ? null : _subCtrl.text.trim(),
      type: existing?.type,
      lengthInches: double.tryParse(_lengthCtrl.text.trim()),
      steel: _steelCtrl.text.trim().isEmpty ? null : _steelCtrl.text.trim(),
      targetAngle: _angle,
      bevelType: _bevel,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      photoPath: existing?.photoPath,
      tone: existing?.tone ?? KnifeTone.regular,
      lastSharpenedAt: existing?.lastSharpenedAt,
      lifetimeStrokes: existing?.lifetimeStrokes ?? 0,
      createdAt: existing?.createdAt ?? DateTime.now().toUtc(),
    );
    await repo.save(knife);
    if (!mounted) return;
    context.pop();
  }

  void _nudge(double delta) {
    setState(() {
      final next = (_angle + delta).clamp(_angleMin, _angleMax);
      _angle = (next * 2).round() / 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: SsColors.bgApp,
      appBar: AppBar(
        backgroundColor: SsColors.bgApp,
        elevation: 0,
        leading: TextButton(
          onPressed: () => context.pop(),
          child: const Text('Cancel'),
        ),
        leadingWidth: 84,
        title: SsKicker(_editing ? 'Edit knife' : 'New knife'),
        actions: [
          TextButton(
            onPressed: _isValid ? _save : null,
            child: Text(
              'Save',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: _isValid ? SsColors.steelDeep : SsColors.inkSoft,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            SsSpacing.s5_5, 8, SsSpacing.s5_5, 24),
        children: [
          const _PhotoSlot(),
          const SizedBox(height: 18),
          _FormCard(
            children: [
              _FormField(label: 'Name', controller: _nameCtrl, hint: 'Tojiro Petty'),
              _FormField(
                  label: 'Description', controller: _subCtrl, hint: 'Petty 6" · VG-10'),
              _FormField(
                  label: 'Length (in)',
                  controller: _lengthCtrl,
                  hint: '6.0',
                  keyboard: TextInputType.number),
              _FormField(label: 'Steel', controller: _steelCtrl, hint: 'VG-10'),
            ],
          ),
          const SizedBox(height: 18),
          _AngleHero(
            angle: _angle,
            onMinus: () => _nudge(-_angleStep),
            onPlus: () => _nudge(_angleStep),
          ),
          const SizedBox(height: 12),
          _PresetRow(
            angle: _angle,
            onPick: (v) => setState(() => _angle = v),
          ),
          const SizedBox(height: 16),
          _BevelSegment(
            value: _bevel,
            angle: _angle,
            onChanged: (v) => setState(() => _bevel = v),
          ),
          const SizedBox(height: 18),
          SsCard(
            padding: const EdgeInsets.all(SsSpacing.s4_5),
            child: TextField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Notes (optional)',
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isValid ? _save : null,
              child: Text(_editing ? 'Save changes' : 'Save knife'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo picker — coming soon')),
      ),
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SsRadius.card),
          border: Border.all(color: SsColors.hairline2, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.camera_alt_outlined, color: SsColors.ink2),
            SizedBox(height: 6),
            Text(
              'Add a photo',
              style: TextStyle(
                fontSize: SsFontSize.bodySm,
                fontWeight: FontWeight.w600,
                color: SsColors.ink2,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Camera · Library · Skip',
              style: TextStyle(fontSize: SsFontSize.caption, color: SsColors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, color: SsColors.hairline));
      rows.add(children[i]);
    }
    return SsCard(child: Column(children: rows));
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboard = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType keyboard;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: SsSpacing.s4_5, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: SsKicker(label),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: const TextStyle(fontSize: SsFontSize.body),
            ),
          ),
        ],
      ),
    );
  }
}

class _AngleHero extends StatelessWidget {
  const _AngleHero({
    required this.angle,
    required this.onMinus,
    required this.onPlus,
  });
  final double angle;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final fmt = angle.truncateToDouble() == angle
        ? angle.toStringAsFixed(0)
        : angle.toStringAsFixed(1);
    return SsCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      child: Row(
        children: [
          _RoundButton(icon: Icons.remove, onTap: onMinus),
          Expanded(
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmt,
                    style: TextStyle(
                      fontSize: SsFontSize.display,
                      fontWeight: FontWeight.w600,
                      color: SsColors.ink,
                      fontFamily: SsFontFamily.mono,
                      fontFeatures: SsFontFamily.monoFeatures,
                      letterSpacing: SsTracking.absoluteFor(
                          SsTracking.tight3, SsFontSize.display),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      '°',
                      style: TextStyle(
                        fontSize: SsFontSize.h2Lg,
                        color: SsColors.inkMuted,
                        fontFamily: SsFontFamily.mono,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _RoundButton(icon: Icons.add, onTap: onPlus),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: SsColors.surfaceSunk,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: SsColors.ink),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow({required this.angle, required this.onPick});
  final double angle;
  final ValueChanged<double> onPick;

  @override
  Widget build(BuildContext context) {
    final presets = _AddKnifeScreenState._presets;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in presets)
          SsFilterChip(
            label: '${p.truncateToDouble() == p ? p.toStringAsFixed(0) : p.toStringAsFixed(1)}°',
            selected: (p - angle).abs() < 0.01,
            onTap: () => onPick(p),
          ),
      ],
    );
  }
}

class _BevelSegment extends StatelessWidget {
  const _BevelSegment({
    required this.value,
    required this.angle,
    required this.onChanged,
  });
  final BevelType value;
  final double angle;
  final ValueChanged<BevelType> onChanged;

  @override
  Widget build(BuildContext context) {
    final helper = value == BevelType.double
        ? 'Double bevel · inclusive ≈ ${(angle * 2).toStringAsFixed(0)}°'
        : 'Single bevel';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: SsColors.surfaceSunk,
            borderRadius: BorderRadius.circular(SsRadius.card),
          ),
          child: Row(
            children: [
              _BevelChoice(
                label: 'Double',
                selected: value == BevelType.double,
                onTap: () => onChanged(BevelType.double),
              ),
              _BevelChoice(
                label: 'Single',
                selected: value == BevelType.single,
                onTap: () => onChanged(BevelType.single),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            helper,
            style: const TextStyle(
              fontSize: SsFontSize.caption,
              color: SsColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _BevelChoice extends StatelessWidget {
  const _BevelChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? SsColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(SsRadius.md2),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: SsFontSize.btn,
                fontWeight: FontWeight.w600,
                color: selected ? SsColors.ink : SsColors.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
