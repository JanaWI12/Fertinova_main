import 'package:flutter/material.dart';
import 'package:fertinova/AI_SYS/front_ai/constants.dart';

// ── Section Header Row ────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String emoji;
  final String titleEn;
  final String titleAr;

  const SectionHeader({
    super.key,
    required this.emoji,
    required this.titleEn,
    required this.titleAr,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          Text(
            titleEn,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const Text(
            '|',
            style: TextStyle(color: kTextSecondary, fontSize: 17),
          ),
          Text(
            titleAr,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Horizontal Divider ────────────────────────────────────────────────────────

class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: kDivider,
    );
  }
}

// ── Pulsing Border Container ───────────────────────────────────────────────────

class PulsingBorderCard extends StatefulWidget {
  final Widget child;
  final Color borderColor;
  final bool pulse;
  final EdgeInsets padding;
  final double borderRadius;

  const PulsingBorderCard({
    super.key,
    required this.child,
    required this.borderColor,
    this.pulse = false,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 12,
  });

  @override
  State<PulsingBorderCard> createState() => _PulsingBorderCardState();
}

class _PulsingBorderCardState extends State<PulsingBorderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _anim = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    if (widget.pulse) _ctrl.repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.pulse) {
      return _buildCard(1.0);
    }
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => _buildCard(_anim.value),
    );
  }

  Widget _buildCard(double opacity) {
    return Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: widget.borderColor.withOpacity(opacity),
          width: 1.5,
        ),
        boxShadow: widget.pulse
            ? [
                BoxShadow(
                  color: widget.borderColor.withOpacity(0.25 * opacity),
                  blurRadius: 14,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: widget.child,
    );
  }
}

// ── Status Chip ───────────────────────────────────────────────────────────────

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final String? emoji;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 5),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ── Progress Bar ──────────────────────────────────────────────────────────────

class AppProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final Color barColor;
  final String label;

  const AppProgressBar({
    super.key,
    required this.value,
    required this.barColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Stack(
        children: [
          Container(
            height: 26,
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B2A),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          FractionallySizedBox(
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: 26,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          SizedBox(
            height: 26,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}