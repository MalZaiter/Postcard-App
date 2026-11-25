String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) return 'never seen';

  final currentTime = now ?? DateTime.now();
  final lastSeen = DateTime.fromMillisecondsSinceEpoch(millis);
  final difference = currentTime.difference(lastSeen);

  if (difference.inSeconds < 60) {
    return 'just now';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  } else if (difference.inHours < 24) {
    return '${difference.inHours} h ago';
  } else {
    return '${difference.inDays} d ago';
  }
}