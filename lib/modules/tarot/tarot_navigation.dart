import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_router.dart';
import '../lunara_data/lunara_user_cubit.dart';

void openDailyTarot(BuildContext context) {
  final cubit = context.read<LunaraUserCubit>();
  final date = cubit.today();
  final reading = cubit.dailyReadingFor(date);
  if (reading != null) {
    context.router.push(TarotResultRoute(reading: reading));
  } else if (cubit.state.deletedDailyDates.contains(date)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bạn đã xóa lượt rút của ngày hôm nay.')),
    );
  } else {
    context.router.push(
      TarotPickCardsRoute(spreadId: 'yes_no', dailyDate: date),
    );
  }
}
