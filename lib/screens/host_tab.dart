import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:powerbunkhost/core/tokens.dart';
import 'package:powerbunkhost/models/charger.dart';
import 'package:powerbunkhost/widgets/pb_wordmark.dart';
import 'package:powerbunkhost/models/home_data.dart';
import 'package:powerbunkhost/widgets/charger_status_badge.dart';
import 'package:powerbunkhost/widgets/pb_badged.dart';
import 'package:powerbunkhost/widgets/pb_button.dart';
import 'package:powerbunkhost/widgets/pb_footer.dart';
import 'package:powerbunkhost/widgets/pb_header.dart';

/// Host tab: quick stats and the list of the host's chargers.
class HostTab extends StatelessWidget {
  const HostTab({
    super.key,
    required this.data,
    required this.onAdd,
    required this.onEdit,
    required this.onShowOnMap,
    required this.onDetails,
    required this.onBell,
    required this.onProfile,
  });

  final HomeData data;
  final VoidCallback onAdd;
  final void Function(Charger) onEdit;
  final void Function(Charger) onShowOnMap;
  final void Function(Charger) onDetails;
  final VoidCallback onBell;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: 56,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _Logo(),
                  Row(
                    children: [
                      PbBadged(
                        label: data.bellLabel,
                        child: PbIconButton(
                          icon: LucideIcons.bell,
                          label: 'Notifications',
                          onTap: onBell,
                        ),
                      ),
                      const SizedBox(width: 8),
                      PbBadged(
                        label: data.profileIncomplete ? '!' : null,
                        child: PbIconButton(
                          icon: LucideIcons.user,
                          label: 'Profile',
                          onTap: onProfile,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: _body()),
          PbFooter(
            child: PbButton(
              label: data.isEmpty ? 'List my charging space' : 'Add another charger',
              icon: LucideIcons.plus,
              gradient: true,
              onPressed: data.loading || data.hasError ? null : onAdd,
            ),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    if (data.loading) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: PbColors.blue,
          ),
        ),
      );
    }
    if (data.hasError) {
      return const _Message(
        title: "Couldn't load your chargers",
        body: 'Check your connection and reopen the app.',
      );
    }
    if (data.isEmpty) {
      return const _Message(
        title: 'No chargers yet',
        body: 'List your first charging space and it will show up here.',
      );
    }

    final int n = data.chargers.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      children: [
        const Text('Your chargers', style: PbText.h1),
        const SizedBox(height: 6),
        Text(
          n == 1 ? '1 charging space listed' : '$n charging spaces listed',
          style: PbText.body,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _Stat(
                value: '$n',
                label: 'Listed',
                bg: PbColors.white,
                fg: PbColors.indigo,
                bordered: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                value: '${data.approvedCount}',
                label: 'Approved',
                bg: PbColors.purpleTint,
                fg: PbColors.blue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Stat(
                value: '${data.reviewCount}',
                label: 'Under review',
                bg: PbColors.orangeTint,
                fg: PbColors.burntOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (int i = 0; i < n; i++) ...[
          _FadeSlideIn(
            key: ValueKey(data.chargers[i].id),
            index: i,
            child: _ChargerCard(
              charger: data.chargers[i],
              name: data.chargers[i].displayName(data.firstName),
              address: data.chargers[i].addressTitle.isNotEmpty
                  ? data.chargers[i].addressTitle
                  : data.chargers[i].addressSubtitle,
              onTap: () => onEdit(data.chargers[i]),
              onMap: () => onShowOnMap(data.chargers[i]),
              onDetails: () => onDetails(data.chargers[i]),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return const PbWordmark(height: 38, color: PbColors.indigo);
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.bg,
    required this.fg,
    this.bordered = false,
  });

  final String value;
  final String label;
  final Color bg;
  final Color fg;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PbRadii.row),
        border: bordered ? Border.all(color: PbColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: PbText.family,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: PbText.family,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: PbColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChargerCard extends StatelessWidget {
  const _ChargerCard({
    required this.charger,
    required this.name,
    required this.address,
    required this.onTap,
    required this.onMap,
    required this.onDetails,
  });

  final Charger charger;
  final String name;
  final String address;
  final VoidCallback onTap;
  final VoidCallback onMap;
  final VoidCallback onDetails;

  String? get _detailsLabel => switch (charger.stage) {
    ChargerStage.addDetails => 'Add details to go live',
    ChargerStage.detailsInProgress => 'Continue details',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final String? detailsLabel = _detailsLabel;
    return Material(
      color: PbColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PbRadii.card),
        side: const BorderSide(color: PbColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(PbRadii.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PbColors.yellow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(LucideIcons.zap, size: 24, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: PbText.family,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        letterSpacing: -0.3,
                        color: PbColors.indigo,
                      ),
                    ),
                    if (address.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(LucideIcons.mapPin,
                              size: 14, color: PbColors.muted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PbText.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    ChargerStatusBadge(charger: charger),
                    if (detailsLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onDetails,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 9),
                            decoration: BoxDecoration(
                              gradient: PbColors.brandGradient,
                              borderRadius:
                              BorderRadius.circular(PbRadii.chip),
                            ),
                            child: Text(
                              detailsLabel,
                              style: const TextStyle(
                                fontFamily: PbText.family,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                children: [
                  _RoundAction(
                    icon: LucideIcons.mapPin,
                    label: 'Show on map',
                    onTap: onMap,
                    filled: true,
                  ),
                  const SizedBox(height: 8),
                  _RoundAction(
                    icon: LucideIcons.pencil,
                    label: 'Edit charger',
                    onTap: onTap,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: filled ? PbColors.purpleTint : PbColors.cream,
            shape: BoxShape.circle,
            border: filled ? null : Border.all(color: PbColors.line),
          ),
          child: Icon(
            icon,
            size: 16,
            color: filled ? PbColors.blue : PbColors.indigo,
          ),
        ),
      ),
    );
  }
}

/// Each card fades and slides up once, slightly staggered by position.
class _FadeSlideIn extends StatelessWidget {
  const _FadeSlideIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + index.clamp(0, 6) * 70),
      curve: PbMotion.curve,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: PbColors.yellow,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(LucideIcons.zap, size: 34, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: PbText.cardTitle),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center, style: PbText.body),
          ],
        ),
      ),
    );
  }
}