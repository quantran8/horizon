import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../atmosphere.dart';

/// The chosen sky [Atmosphere], persisted so it survives restarts. On first
/// launch (nothing stored) it starts at [Atmosphere.fallback] and stays there
/// until the persisted choice, if any, resolves.
///
/// Mirrors `LocaleController` (see locale_provider.dart): lazy load in [build],
/// write-through on [setAtmosphere].
class AtmosphereController extends Notifier<Atmosphere> {
  static const _prefsKey = 'app_atmosphere';

  @override
  Atmosphere build() {
    _load();
    return Atmosphere.fallback;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_prefsKey);
    if (name != null && name.isNotEmpty) {
      state = Atmosphere.fromName(name);
    }
  }

  /// Choose a new atmosphere and persist it.
  Future<void> setAtmosphere(Atmosphere atmosphere) async {
    state = atmosphere;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, atmosphere.name);
  }
}

final atmosphereProvider =
    NotifierProvider<AtmosphereController, Atmosphere>(AtmosphereController.new);
