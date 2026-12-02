import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../shared/lunara/lunara_colors.dart';
import '../../../shared/lunara/lunara_glass.dart';
import '../../../shared/lunara/lunara_typography.dart';
import '../../lunara_data/lunara_catalog.dart';
import '../../lunara_data/lunara_content.dart';

@RoutePage()
class ZodiacCompatibilityScreen extends StatefulWidget {
  const ZodiacCompatibilityScreen({super.key});

  @override
  State<ZodiacCompatibilityScreen> createState() =>
      _ZodiacCompatibilityScreenState();
}

class _ZodiacCompatibilityScreenState extends State<ZodiacCompatibilityScreen> {
  String _first = 'pisces';
  String _second = 'cancer';

  Widget _signPicker(String label, String id, ValueChanged<String> onChanged) =>
      Expanded(
        child: DropdownButtonFormField<String>(
          initialValue: id,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            for (final sign in LunaraCatalog.zodiacSigns)
              DropdownMenuItem(
                value: sign.id,
                child: Text(
                  '${sign.symbol} ${sign.nameVi}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final first = LunaraCatalog.zodiacById(_first);
    final second = LunaraCatalog.zodiacById(_second);
    return Scaffold(
      backgroundColor: LunaraColors.bgVoid,
      body: CosmicBackground(
        child: SafeArea(
          child: Column(
            children: [
              const LunaraAppBar(title: 'Hợp cung', subtitle: 'Cung & Sao'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    LiquidGlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          _signPicker(
                            'Bạn',
                            _first,
                            (value) => setState(() => _first = value),
                          ),
                          IconButton(
                            tooltip: 'Đổi vị trí hai cung',
                            icon: const Icon(Icons.swap_horiz_rounded),
                            onPressed: () => setState(() {
                              final previous = _first;
                              _first = _second;
                              _second = previous;
                            }),
                          ),
                          _signPicker(
                            'Đối phương',
                            _second,
                            (value) => setState(() => _second = value),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    LiquidGlassCard(
                      goldAccent: true,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${first.nameVi} × ${second.nameVi}',
                            style: LunaraTypography.displayMedium(),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            compatibilitySummary(first.element, second.element),
                            style: LunaraTypography.body(),
                          ),
                        ],
                      ),
                    ),
                    const LunaraDisclaimer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
