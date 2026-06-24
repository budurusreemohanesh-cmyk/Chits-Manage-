import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/local_data_service.dart';
import '../../main.dart' show localDataServiceInstance;

/// Provides the pre-initialized LocalDataService singleton.
/// Replace this provider with a real backend service when ready.
final localDataProvider = Provider<LocalDataService>((ref) {
  return localDataServiceInstance;
});
