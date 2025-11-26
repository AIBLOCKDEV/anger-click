class RageEpisode {
  final String timestamp;
  final int intensity;
  final String? notes;
  final List<String>? tags;

  RageEpisode({
    required this.timestamp,
    required this.intensity,
    this.notes,
    this.tags,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp,
      'intensity': intensity,
      'notes': notes,
      'tags': tags,
    };
  }

  factory RageEpisode.fromJson(Map<String, dynamic> json) {
    return RageEpisode(
      timestamp: json['timestamp'] as String,
      intensity: json['intensity'] as int,
      notes: json['notes'] as String?,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
    );
  }
}

