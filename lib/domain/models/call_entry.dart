/// Direction/outcome of a call in the history list.
enum CallDirection { incoming, outgoing, missed }

/// A single entry in the call history (clean domain model).
class CallEntry {
  const CallEntry({
    required this.id,
    required this.name,
    required this.direction,
    required this.time,
    this.isVideo = false,
    this.count = 1,
  });

  final String id;
  final String name;
  final CallDirection direction;

  /// Relative label, e.g. `Hoje, 09:12` or `Ontem`.
  final String time;
  final bool isVideo;

  /// Number of grouped calls in a row (shown as `(3)`).
  final int count;

  bool get isMissed => direction == CallDirection.missed;
}
