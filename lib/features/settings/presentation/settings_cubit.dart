import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/app_preferences.dart';

class SettingsCubit extends Cubit<AppPreferences> {
  SettingsCubit(this._repository) : super(_repository.load());
  final PreferencesRepository _repository;

  Future<void> update(AppPreferences preferences) {
    emit(preferences);
    return _repository.save(preferences);
  }
}
