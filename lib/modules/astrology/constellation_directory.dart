import 'package:flutter/material.dart';
import '../lunara_data/lunara_catalog.dart';

// Official Latin names adopted by the International Astronomical Union.
const constellationNames = [
  'Andromeda',
  'Antlia',
  'Apus',
  'Aquarius',
  'Aquila',
  'Ara',
  'Aries',
  'Auriga',
  'Boötes',
  'Caelum',
  'Camelopardalis',
  'Cancer',
  'Canes Venatici',
  'Canis Major',
  'Canis Minor',
  'Capricornus',
  'Carina',
  'Cassiopeia',
  'Centaurus',
  'Cepheus',
  'Cetus',
  'Chamaeleon',
  'Circinus',
  'Columba',
  'Coma Berenices',
  'Corona Australis',
  'Corona Borealis',
  'Corvus',
  'Crater',
  'Crux',
  'Cygnus',
  'Delphinus',
  'Dorado',
  'Draco',
  'Equuleus',
  'Eridanus',
  'Fornax',
  'Gemini',
  'Grus',
  'Hercules',
  'Horologium',
  'Hydra',
  'Hydrus',
  'Indus',
  'Lacerta',
  'Leo',
  'Leo Minor',
  'Lepus',
  'Libra',
  'Lupus',
  'Lynx',
  'Lyra',
  'Mensa',
  'Microscopium',
  'Monoceros',
  'Musca',
  'Norma',
  'Octans',
  'Ophiuchus',
  'Orion',
  'Pavo',
  'Pegasus',
  'Perseus',
  'Phoenix',
  'Pictor',
  'Pisces',
  'Piscis Austrinus',
  'Puppis',
  'Pyxis',
  'Reticulum',
  'Sagitta',
  'Sagittarius',
  'Scorpius',
  'Sculptor',
  'Scutum',
  'Serpens',
  'Sextans',
  'Taurus',
  'Telescopium',
  'Triangulum',
  'Triangulum Australe',
  'Tucana',
  'Ursa Major',
  'Ursa Minor',
  'Vela',
  'Virgo',
  'Volans',
  'Vulpecula',
];

class ConstellationDirectory extends StatefulWidget {
  const ConstellationDirectory({super.key});

  @override
  State<ConstellationDirectory> createState() => _ConstellationDirectoryState();
}

class _ConstellationDirectoryState extends State<ConstellationDirectory> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final articles = {
      for (final c in LunaraCatalog.constellations) c.nameEn: c,
    };
    final names = constellationNames
        .where(
          (name) => '$name ${articles[name]?.nameVi ?? ''}'
              .toLowerCase()
              .contains(_query),
        )
        .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Text('88 chòm sao', style: Theme.of(context).textTheme.titleLarge),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Tìm chòm sao',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (text) =>
                  setState(() => _query = text.trim().toLowerCase()),
            ),
            if (names.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Không tìm thấy chòm sao.'),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: names.length,
                itemBuilder: (context, index) {
                  final name = names[index];
                  final detail = articles[name];
                  if (detail == null) return ListTile(title: Text(name));
                  return ExpansionTile(
                    key: ValueKey(name),
                    title: Text(name),
                    subtitle: Text(detail.nameVi),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(detail.description),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
