import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rx_shared_preferences/rx_shared_preferences.dart';

/// 3 Liquid Glass rendering tiers as specified in `01_UI_UX_DESIGN_GUIDE.md`
/// and Screen 07 / 08 / 10.
enum GlassQuality {
  full, // Blur + specular highlight + luminous tint
  lite, // Lighter blur, static border
  fallback, // Zero blur, opaque high-contrast dark surface (A11Y / low-end)
}

class GlassQualityCubit extends Cubit<GlassQuality> {
  GlassQualityCubit({SharedPreferences? prefs})
    : _prefs = prefs,
      super(
        GlassQuality.values.firstWhere(
          (mode) => mode.name == prefs?.getString('lunara_glass_quality'),
          orElse: () => GlassQuality.full,
        ),
      );

  final SharedPreferences? _prefs;

  void setQuality(GlassQuality quality) {
    if (quality == state) return;
    emit(quality);
    _prefs?.setString('lunara_glass_quality', quality.name);
  }

  void toggleFallback() {
    setQuality(
      state == GlassQuality.fallback
          ? GlassQuality.full
          : GlassQuality.fallback,
    );
  }
}
