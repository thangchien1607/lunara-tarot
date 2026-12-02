import 'package:flutter/material.dart';

import '../../shared/lunara/lunara_colors.dart';
import 'lunara_content.dart';

class ZodiacSignData {
  final String id;
  final String nameVi;
  final String nameEn;
  final String symbol;
  final String dateRange;
  final String element;
  final String ruler;
  final String quality;
  final String luckyColor;
  final String luckyNumber;
  final String luckyHour;
  final String tagline;
  final String mythology;
  final List<String> traits;
  final String strengths;
  final String cautions;
  final int loveScore;
  final int workScore;
  final int moneyScore;
  final int healthScore;
  final int familyScore;

  const ZodiacSignData({
    required this.id,
    required this.nameVi,
    required this.nameEn,
    required this.symbol,
    required this.dateRange,
    required this.element,
    required this.ruler,
    required this.quality,
    required this.luckyColor,
    required this.luckyNumber,
    required this.luckyHour,
    required this.tagline,
    required this.mythology,
    required this.traits,
    required this.strengths,
    required this.cautions,
    required this.loveScore,
    required this.workScore,
    required this.moneyScore,
    required this.healthScore,
    required this.familyScore,
  });
}

class TarotCardData {
  final String id;
  final int index;
  final String numeral;
  final String nameEn;
  final String nameVi;
  final String suit; // 'major', 'wands', 'cups', 'swords', 'pentacles'
  final String suitVi;
  final String symbol;
  final List<String> keywords;
  final String message;
  final String advice;

  const TarotCardData({
    required this.id,
    required this.index,
    required this.numeral,
    required this.nameEn,
    required this.nameVi,
    required this.suit,
    required this.suitVi,
    required this.symbol,
    required this.keywords,
    required this.message,
    required this.advice,
  });
}

class TarotSpreadData {
  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final int cardCount;
  final List<String> slotLabels;
  final IconData icon;
  final Color accent;
  final bool questionRequired;

  const TarotSpreadData({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.cardCount,
    required this.slotLabels,
    required this.icon,
    required this.accent,
    required this.questionRequired,
  });
}

class ConstellationData {
  final String nameVi;
  final String nameEn;
  final String subtitle;
  final String brightestStar;
  final String bestSeason;
  final String description;

  const ConstellationData({
    required this.nameVi,
    required this.nameEn,
    required this.subtitle,
    required this.brightestStar,
    required this.bestSeason,
    required this.description,
  });
}

class LunaraCatalog {
  LunaraCatalog._();

  static late List<ZodiacSignData> zodiacSigns;
  static late List<TarotSpreadData> tarotSpreads;
  static late List<TarotCardData> all78TarotCards;
  static late HoroscopeIndex horoscopes;
  static late String version;
  static late Map<String, ZodiacSignData> _signsById;
  static late Map<String, TarotCardData> _cardsById;
  static late Map<String, String> _searchTextById;

  static void load(JsonObject json) {
    final astrology = json['astrology'] as JsonObject;
    final tarot = json['tarot'] as JsonObject;
    version = json['version'] as String;
    horoscopes = HoroscopeIndex(astrology['dailyHoroscopes'] as JsonObject);
    zodiacSigns = List.unmodifiable(
      (astrology['signs'] as List).cast<JsonObject>().map((sign) {
        final scores = sign['scores'] as JsonObject;
        return ZodiacSignData(
          id: sign['id'],
          nameVi: sign['nameVi'],
          nameEn: sign['nameEn'],
          symbol: sign['symbol'],
          dateRange: sign['dateRange'],
          element: sign['element'],
          ruler: sign['ruler'],
          quality: sign['quality'],
          luckyColor: sign['luckyColor'],
          luckyNumber: sign['luckyNumber'],
          luckyHour: sign['luckyHour'],
          tagline: sign['tagline'],
          mythology: sign['mythology'],
          traits: List<String>.unmodifiable(sign['traits']),
          strengths: sign['strengths'],
          cautions: sign['cautions'],
          loveScore: scores['love'],
          workScore: scores['work'],
          moneyScore: scores['money'],
          healthScore: scores['health'],
          familyScore: scores['family'],
        );
      }),
    );
    _signsById = {for (final sign in zodiacSigns) sign.id: sign};
    all78TarotCards = List.unmodifiable(
      (tarot['cards'] as List).cast<JsonObject>().map(
        (card) => TarotCardData(
          id: card['id'],
          index: card['index'],
          numeral: card['numeral'],
          nameEn: card['nameEn'],
          nameVi: card['nameVi'],
          suit: card['suit'],
          suitVi: card['suitVi'],
          symbol: card['symbol'],
          keywords: List<String>.unmodifiable(card['keywords']),
          message: card['uprightMeaning'],
          advice: card['advice'],
        ),
      ),
    );
    if (all78TarotCards.length != 78 ||
        _signsById.length != zodiacIds.length ||
        !zodiacIds.every(_signsById.containsKey)) {
      throw const FormatException('Invalid Lunara catalog');
    }
    for (final (index, card) in all78TarotCards.indexed) {
      if (card.index != index || card.id != tarotCardId(index)) {
        throw const FormatException('Tarot IDs and indices must remain stable');
      }
    }
    _cardsById = {for (final card in all78TarotCards) card.id: card};
    _searchTextById = {
      for (final card in all78TarotCards)
        card.id: '${card.nameEn} ${card.nameVi} ${card.numeral}'.toLowerCase(),
    };
    const styles = {
      'yes_no': (Icons.bolt_rounded, LunaraColors.accentGold),
      'love_3': (Icons.favorite_rounded, LunaraColors.accentRose),
      'career_3': (Icons.auto_awesome_rounded, LunaraColors.accentCyan),
      'classic_3': (Icons.timelapse_rounded, LunaraColors.accentViolet),
      'year_5': (Icons.calendar_month_rounded, LunaraColors.accentMint),
    };
    tarotSpreads = List.unmodifiable(
      (tarot['spreads'] as List)
          .cast<JsonObject>()
          .where((spread) => styles.containsKey(spread['id']))
          .map((spread) {
            final (icon, color) = styles[spread['id']]!;
            return TarotSpreadData(
              id: spread['id'],
              badge: spread['badge'],
              title: spread['title'],
              subtitle: spread['subtitle'],
              cardCount: spread['cardCount'],
              slotLabels: List<String>.unmodifiable(spread['slotLabels']),
              questionRequired: spread['questionRequired'] == true,
              icon: icon,
              accent: color,
            );
          }),
    );
  }

  static ZodiacSignData zodiacById(String id) =>
      _signsById[id] ?? _signsById['pisces']!;

  static TarotCardData? tarotById(String id) => _cardsById[id];

  static List<TarotCardData> searchTarot(String suit, String text) {
    final query = text.trim().toLowerCase();
    return all78TarotCards
        .where(
          (card) =>
              (suit == 'all' || suit == card.suit) &&
              _searchTextById[card.id]!.contains(query),
        )
        .toList();
  }

  static TarotCardData get theStarCard => all78TarotCards[17];

  static const List<ConstellationData> constellations = [
    ConstellationData(
      nameVi: 'Chòm sao Lạp Hộ',
      nameEn: 'Orion',
      subtitle: 'Orion · Thợ săn vĩ đại trên bầu trời đêm',
      brightestStar: 'Rigel (0.13m)',
      bestSeason: 'Tháng 11 – 3',
      description:
          'Một trong những chòm sao rực rỡ và dễ nhận ra nhất vào mùa đông tại Việt Nam, nổi bật với ba ngôi sao thẳng hàng tạo thành chiếc đai lưng huyền thoại của chàng thợ săn Lạp Hộ.',
    ),
    ConstellationData(
      nameVi: 'Chòm sao Đại Hùng',
      nameEn: 'Ursa Major',
      subtitle: 'Ursa Major · Bắc Đẩu Thất Tinh dẫn lối',
      brightestStar: 'Alioth (1.76m)',
      bestSeason: 'Tháng 3 – 6',
      description:
          'Nổi tiếng với nhóm 7 ngôi sao Bắc Đẩu hình chiếc gáo, giúp định hướng tìm sao Bắc Cực trên bầu trời phương Bắc.',
    ),
    ConstellationData(
      nameVi: 'Chòm sao Thiên Hậu',
      nameEn: 'Cassiopeia',
      subtitle: 'Cassiopeia · Vương miện chữ W rực sáng',
      brightestStar: 'Schedar (2.24m)',
      bestSeason: 'Tháng 10 – 1',
      description:
          'Dễ nhận diện nhờ 5 ngôi sao sáng xếp thành hình chữ W hoặc M nằm gần dải Ngân Hà.',
    ),
    ConstellationData(
      nameVi: 'Chòm sao Thiên Yết',
      nameEn: 'Scorpius',
      subtitle: 'Scorpius · Trái tim đỏ Antares',
      brightestStar: 'Antares (1.06m)',
      bestSeason: 'Tháng 6 – 8',
      description:
          'Chòm sao mùa hè rực rỡ với ngôi sao siêu khổng lồ đỏ Antares tỏa sáng như trái tim của bọ cạp.',
    ),
  ];
}
