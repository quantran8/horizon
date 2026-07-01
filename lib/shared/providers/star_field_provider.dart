import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../star_formation/star_formation.dart';

/// A single shared [StarField] for the Universe backdrop. Generated once
/// (deterministic) and reused across rebuilds — never per-frame or per-star.
final starFieldProvider = Provider<StarField>((ref) => StarField.generate());
