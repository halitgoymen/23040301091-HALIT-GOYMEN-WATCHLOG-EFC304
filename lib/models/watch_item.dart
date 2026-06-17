class WatchItem {
  final int? id;
  final int userId;        // hangi kullanıcıya ait
  final String title;
  final String type;       // 'Film', 'Dizi', 'Anime'
  final String status;     // 'İzleniyor', 'Tamamlandı', 'İzlenecek'
  final int rating;        // 0-10
  final String notes;
  final int isFavorite;    // 0 veya 1
  final String createdAt;
  final int episode;       // kaçıncı bölümde (İzleniyor için)
  final String watchLink;  // izleme linki

  WatchItem({
    this.id,
    required this.userId,
    required this.title,
    required this.type,
    required this.status,
    required this.rating,
    required this.notes,
    required this.isFavorite,
    required this.createdAt,
    this.episode = 0,
    this.watchLink = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'type': type,
      'status': status,
      'rating': rating,
      'notes': notes,
      'isFavorite': isFavorite,
      'createdAt': createdAt,
      'episode': episode,
      'watchLink': watchLink,
    };
  }

  factory WatchItem.fromMap(Map<String, dynamic> map) {
    return WatchItem(
      id: map['id'],
      userId: map['userId'] ?? 0,
      title: map['title'],
      type: map['type'],
      status: map['status'],
      rating: map['rating'],
      notes: map['notes'] ?? '',
      isFavorite: map['isFavorite'] ?? 0,
      createdAt: map['createdAt'],
      episode: map['episode'] ?? 0,
      watchLink: map['watchLink'] ?? '',
    );
  }

  WatchItem copyWith({
    int? id,
    int? userId,
    String? title,
    String? type,
    String? status,
    int? rating,
    String? notes,
    int? isFavorite,
    String? createdAt,
    int? episode,
    String? watchLink,
  }) {
    return WatchItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      type: type ?? this.type,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      episode: episode ?? this.episode,
      watchLink: watchLink ?? this.watchLink,
    );
  }
}
