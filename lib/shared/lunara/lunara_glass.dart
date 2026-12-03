import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'glass_quality_cubit.dart';
import 'lunara_colors.dart';
import 'lunara_typography.dart';

/// Module-specific ambient lighting moods matching `01_UI_UX_DESIGN_GUIDE.md` §3.2
enum CosmicMood {
  defaultCosmic,
  palmistryWarm,
  tarotDeep,
  zodiacElement,
  constellationNight,
}

/// Cosmic background with glowing nebula orbs and a static starfield.
class CosmicBackground extends StatelessWidget {
  final Widget child;
  final CosmicMood mood;
  final Color? customOrbColor;

  const CosmicBackground({
    super.key,
    required this.child,
    this.mood = CosmicMood.defaultCosmic,
    this.customOrbColor,
  });

  (Color, Color, Color) _moodOrbs() {
    if (customOrbColor != null) {
      return (
        customOrbColor!.withValues(alpha: 0.32),
        LunaraColors.bgAurora.withValues(alpha: 0.40),
        LunaraColors.accentGold.withValues(alpha: 0.16),
      );
    }
    switch (mood) {
      case CosmicMood.palmistryWarm:
        return (
          LunaraColors.accentGold.withValues(alpha: 0.24),
          LunaraColors.bgAurora.withValues(alpha: 0.42),
          const Color(0xFFFFA552).withValues(alpha: 0.14),
        );
      case CosmicMood.tarotDeep:
        return (
          LunaraColors.bgAurora.withValues(alpha: 0.48),
          const Color(0xFF1A2563).withValues(alpha: 0.45),
          LunaraColors.accentViolet.withValues(alpha: 0.22),
        );
      case CosmicMood.zodiacElement:
        return (
          LunaraColors.elementWater.withValues(alpha: 0.30),
          LunaraColors.bgAurora.withValues(alpha: 0.42),
          LunaraColors.accentGold.withValues(alpha: 0.18),
        );
      case CosmicMood.constellationNight:
        return (
          const Color(0xFF10204A).withValues(alpha: 0.55),
          const Color(0xFF281B5A).withValues(alpha: 0.36),
          LunaraColors.accentCyan.withValues(alpha: 0.14),
        );
      case CosmicMood.defaultCosmic:
        return (
          LunaraColors.bgAurora.withValues(alpha: 0.45),
          LunaraColors.accentViolet.withValues(alpha: 0.24),
          LunaraColors.accentGold.withValues(alpha: 0.18),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final quality = context.watch<GlassQualityCubit>().state;
    final (orb1, orb2, orb3) = _moodOrbs();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LunaraColors.bgVoid,
            LunaraColors.bgMidnight,
            Color(0xFF0A0819),
            LunaraColors.bgVoid,
          ],
          stops: [0.0, 0.38, 0.78, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (quality != GlassQuality.fallback) ...[
            Positioned(
              top: -96,
              left: -70,
              child: IgnorePointer(child: _AmbientOrb(size: 320, color: orb1)),
            ),
            Positioned(
              top: 206,
              right: -90,
              child: IgnorePointer(child: _AmbientOrb(size: 280, color: orb2)),
            ),
            Positioned(
              bottom: -72,
              left: 30,
              child: IgnorePointer(child: _AmbientOrb(size: 260, color: orb3)),
            ),
          ],
          IgnorePointer(
            child: CustomPaint(
              painter: _StarfieldPainter(
                opacityScale: quality == GlassQuality.fallback ? 0.35 : 0.85,
              ),
              size: Size.infinite,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _AmbientOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  final double opacityScale;
  const _StarfieldPainter({this.opacityScale = 0.8});

  static const _stars = [
    (0.12, 0.11, 1.2, false),
    (0.32, 0.08, 1.6, true),
    (0.84, 0.14, 1.1, false),
    (0.75, 0.23, 1.5, false),
    (0.16, 0.29, 1.0, false),
    (0.47, 0.19, 1.8, true),
    (0.21, 0.44, 1.2, false),
    (0.88, 0.39, 1.4, false),
    (0.38, 0.53, 1.1, true),
    (0.72, 0.58, 1.0, false),
    (0.11, 0.71, 1.3, false),
    (0.91, 0.76, 1.6, true),
    (0.55, 0.84, 1.1, false),
    (0.27, 0.90, 1.3, false),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (fx, fy, r, isGold) in _stars) {
      final paint = Paint()
        ..color = (isGold ? LunaraColors.accentGold : Colors.white)
            .withValues(alpha: 0.65 * opacityScale);
      canvas.drawCircle(Offset(size.width * fx, size.height * fy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.opacityScale != opacityScale;
}

/// Core Liquid Glass container supporting Full, Lite, and Fallback tiers
/// with optional elastic scale press animation.
class LiquidGlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? tintColor;
  final Color? borderColor;
  final bool goldAccent;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 26,
    this.blur = 24,
    this.tintColor,
    this.borderColor,
    this.goldAccent = false,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  State<LiquidGlassCard> createState() => _LiquidGlassCardState();
}

class _LiquidGlassCardState extends State<LiquidGlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final quality = context.watch<GlassQualityCubit>().state;
    final isFallback = quality == GlassQuality.fallback;
    final effectiveBlur = switch (quality) {
      GlassQuality.full => widget.blur,
      GlassQuality.lite => widget.blur * 0.5,
      GlassQuality.fallback => 0.0,
    };

    final effectiveBorderColor = widget.borderColor ??
        (widget.goldAccent
            ? LunaraColors.accentGold.withValues(alpha: isFallback ? 0.55 : 0.36)
            : Colors.white.withValues(alpha: isFallback ? 0.22 : 0.16));

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      color: isFallback
          ? (widget.goldAccent
              ? const Color(0xFF211A33)
              : LunaraColors.bgFallbackSurface)
          : null,
      gradient: isFallback
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.tintColor != null
                  ? [
                      widget.tintColor!.withValues(alpha: 0.22),
                      widget.tintColor!.withValues(alpha: 0.07),
                    ]
                  : widget.goldAccent
                      ? [
                          LunaraColors.accentGold.withValues(alpha: 0.16),
                          LunaraColors.accentViolet.withValues(alpha: 0.09),
                          Colors.white.withValues(alpha: 0.04),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.12),
                          LunaraColors.accentViolet.withValues(alpha: 0.06),
                          Colors.white.withValues(alpha: 0.03),
                        ],
            ),
      border: Border.all(color: effectiveBorderColor, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isFallback ? 0.45 : 0.35),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
        if (widget.goldAccent && !isFallback)
          BoxShadow(
            color: LunaraColors.accentGold.withValues(alpha: 0.08),
            blurRadius: 20,
            spreadRadius: -4,
          ),
      ],
    );

    Widget surface = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: effectiveBlur > 0
          ? BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: effectiveBlur,
                sigmaY: effectiveBlur,
              ),
              child: _buildInner(decoration, quality),
            )
          : _buildInner(decoration, quality),
    );

    if (widget.onTap != null) {
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onTap?.call();
        },
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 130),
          curve: Curves.easeOut,
          child: surface,
        ),
      );
    }

    return surface;
  }

  Widget _buildInner(BoxDecoration decoration, GlassQuality quality) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: decoration,
      child: Stack(
        children: [
          if (quality == GlassQuality.full)
            Positioned(
              top: 0,
              left: 24,
              right: 24,
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      (widget.goldAccent
                              ? LunaraColors.accentGold
                              : Colors.white)
                          .withValues(alpha: 0.48),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          Padding(padding: widget.padding, child: widget.child),
        ],
      ),
    );
  }
}

/// Primary gold-tinted or secondary frosted pill button.
class LiquidGlassPillButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double height;
  final bool fullWidth;

  const LiquidGlassPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.leadingIcon,
    this.trailingIcon,
    this.height = 52,
    this.fullWidth = true,
  });

  @override
  State<LiquidGlassPillButton> createState() => _LiquidGlassPillButtonState();
}

class _LiquidGlassPillButtonState extends State<LiquidGlassPillButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.45,
          duration: const Duration(milliseconds: 160),
          child: Container(
            width: widget.fullWidth ? double.infinity : null,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: widget.primary
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        LunaraColors.accentGoldLight,
                        LunaraColors.accentGold,
                        LunaraColors.accentGoldDeep,
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.12),
                        LunaraColors.accentViolet.withValues(alpha: 0.08),
                      ],
                    ),
              border: Border.all(
                color: widget.primary
                    ? Colors.white.withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
              boxShadow: widget.primary
                  ? [
                      BoxShadow(
                        color: LunaraColors.accentGold.withValues(alpha: 0.28),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize:
                  widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.leadingIcon != null) ...[
                  Icon(
                    widget.leadingIcon,
                    size: 18,
                    color: widget.primary
                        ? LunaraColors.textOnGold
                        : LunaraColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LunaraTypography.label(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: widget.primary
                          ? LunaraColors.textOnGold
                          : LunaraColors.textPrimary,
                    ),
                  ),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    widget.trailingIcon,
                    size: 18,
                    color: widget.primary
                        ? LunaraColors.textOnGold
                        : LunaraColors.textPrimary,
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

/// Translucent Liquid Glass chip / tag.
class LiquidGlassChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? accentColor;
  final Widget? leading;

  const LiquidGlassChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.accentColor,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? LunaraColors.accentGold;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected
              ? accent.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 6)],
            Text(
              label,
              style: LunaraTypography.label(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? accent : LunaraColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Top bar with frosted back button, serif/sans title, and optional trailing widget.
class LunaraAppBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBack;

  const LunaraAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          if (showBack)
            GestureDetector(
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: LunaraColors.textPrimary,
                ),
              ),
            ),
          if (showBack) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subtitle != null)
                  Text(
                    subtitle!.toUpperCase(),
                    style: LunaraTypography.caption(
                      fontSize: 10.5,
                      letterSpacing: 1.8,
                      color: LunaraColors.accentGold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LunaraTypography.displaySmall(fontSize: 22),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Subtle badge pill with glowing dot.
class LunaraBadge extends StatelessWidget {
  final String text;
  final Color color;

  const LunaraBadge({
    super.key,
    required this.text,
    this.color = LunaraColors.accentGold,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 6)],
            ),
          ),
          const SizedBox(width: 7),
          Text(
            text,
            style: LunaraTypography.caption(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Required entertainment disclaimer footer.
class LunaraDisclaimer extends StatelessWidget {
  final String? customText;
  const LunaraDisclaimer({super.key, this.customText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        customText ??
            'Nội dung mang tính giải trí và gợi mở, không thay thế lời khuyên chuyên môn.',
        textAlign: TextAlign.center,
        style: LunaraTypography.caption(
          fontSize: 11.5,
          color: LunaraColors.textTertiary,
        ),
      ),
    );
  }
}
