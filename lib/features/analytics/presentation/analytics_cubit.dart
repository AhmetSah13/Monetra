import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/money.dart';

/// A null currency follows the preferred currency from settings.
typedef AnalyticsFilter = ({Currency? currency, int months});

class AnalyticsCubit extends Cubit<AnalyticsFilter> {
  AnalyticsCubit() : super((currency: null, months: 6));

  void selectCurrency(Currency c) => emit((currency: c, months: state.months));
  void selectMonths(int m) => emit((currency: state.currency, months: m));
}
