import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class ScannerLifecycleState {
  const ScannerLifecycleState({
    this.routeActive = false,
    this.cameraPaused = true,
  });

  final bool routeActive;
  final bool cameraPaused;

  ScannerLifecycleState copyWith({bool? routeActive, bool? cameraPaused}) {
    return ScannerLifecycleState(
      routeActive: routeActive ?? this.routeActive,
      cameraPaused: cameraPaused ?? this.cameraPaused,
    );
  }
}

class ScannerLifecycleNotifier extends StateNotifier<ScannerLifecycleState> {
  ScannerLifecycleNotifier() : super(const ScannerLifecycleState());

  void attach() {
    state = state.copyWith(routeActive: true, cameraPaused: false);
  }

  void detach() {
    state = state.copyWith(routeActive: false, cameraPaused: true);
  }

  void pauseCamera() {
    state = state.copyWith(cameraPaused: true);
  }

  void resumeCamera() {
    state = state.copyWith(routeActive: true, cameraPaused: false);
  }
}

final scannerLifecycleProvider =
    StateNotifierProvider<ScannerLifecycleNotifier, ScannerLifecycleState>(
      (ref) => ScannerLifecycleNotifier(),
    );
