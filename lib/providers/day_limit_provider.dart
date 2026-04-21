import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider to track the limit of grouping days (sections) visible in the UI.
/// Initializes to 7 (for 7 days).
final dayLimitProvider = StateProvider<int>((ref) => 7);
