import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared/lunara/lunara_typography.dart';
import '../lunara_data/lunara_clock.dart';
import 'horoscope_cubit.dart';

class DailyHoroscopeText extends StatefulWidget {
  const DailyHoroscopeText({
    super.key,
    required this.sign,
    required this.timeZone,
  });

  final String sign;
  final String timeZone;

  @override
  State<DailyHoroscopeText> createState() => _DailyHoroscopeTextState();
}

class _DailyHoroscopeTextState extends State<DailyHoroscopeText> {
  late String _day;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _day = LunaraClock.day(widget.timeZone);
    _request();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      final day = LunaraClock.day(widget.timeZone);
      if (_day == day) return;
      setState(() => _day = day);
      _request();
    });
  }

  @override
  void didUpdateWidget(covariant DailyHoroscopeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sign == oldWidget.sign && widget.timeZone == oldWidget.timeZone) {
      return;
    }
    _day = LunaraClock.day(widget.timeZone);
    _request();
  }

  void _request() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.sign.isNotEmpty) {
        unawaited(context.read<HoroscopeCubit>().request(widget.sign, _day));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = context.select(
      (HoroscopeCubit cubit) => cubit.state[(widget.sign, _day)],
    );
    if (widget.sign.isEmpty) {
      return Text(
        'Chọn cung hoàng đạo để xem tử vi.',
        style: LunaraTypography.body(),
      );
    }
    if (reading == null) {
      return Text(
        '$_day · Chưa có nội dung hôm nay',
        style: LunaraTypography.body(),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reading.date == _day
              ? reading.date
              : 'Hôm nay chưa có nội dung · Bài ngày ${reading.date}',
          style: LunaraTypography.caption(),
        ),
        const SizedBox(height: 6),
        Text(
          reading.message,
          style: LunaraTypography.serifItalic(fontSize: 16),
        ),
        if (reading.advice.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(reading.advice, style: LunaraTypography.body()),
        ],
      ],
    );
  }
}
