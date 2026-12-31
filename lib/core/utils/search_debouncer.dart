import 'dart:async';
import 'package:dio/dio.dart';

/// Reusable 300ms search debouncer with Dio [CancelToken] cancellation,
/// duplicate suppression, and sequence guards for Vendor screens.
class SearchDebouncer {
  SearchDebouncer({
    this.delay = const Duration(milliseconds: 300),
    this.minQueryLength = 0,
  });

  final Duration delay;
  final int minQueryLength;

  Timer? _timer;
  CancelToken? _activeCancelToken;
  String? _lastDispatchedQuery;
  int _seq = 0;

  void run(
    String rawQuery,
    FutureOr<void> Function(String query, CancelToken cancelToken, int seq)
        onExecute, {
    bool force = false,
  }) {
    final normalized = rawQuery.trim();
    _timer?.cancel();
    if (normalized.isNotEmpty && normalized.length < minQueryLength) return;

    _timer = Timer(delay, () {
      if (!force && normalized == _lastDispatchedQuery) return;
      _lastDispatchedQuery = normalized;
      _activeCancelToken?.cancel('Superseded by newer search query');
      final token = CancelToken();
      _activeCancelToken = token;
      final currentSeq = ++_seq;
      onExecute(normalized, token, currentSeq);
    });
  }

  bool isCurrent(int seq, CancelToken token) =>
      seq == _seq && !token.isCancelled;

  void cancelActive() {
    _timer?.cancel();
    _activeCancelToken?.cancel('Search cancelled');
    _activeCancelToken = null;
  }

  void dispose() => cancelActive();
}
