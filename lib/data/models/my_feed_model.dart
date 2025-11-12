// lib/data/models/my_feed_model.dart

class MyFeedModel {
  final int count;
  final String? next;
  final String? previous;
  final List<MyFeedResult> results;

  MyFeedModel({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory MyFeedModel.fromJson(Map<String, dynamic> json) {
    return MyFeedModel(
      count: json['count'] ?? 0,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List?)
              ?.map((e) => MyFeedResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'next': next,
      'previous': previous,
      'results': results.map((e) => e.toJson()).toList(),
    };
  }
}

class MyFeedResult {
  final int id;
  final String description;
  final String image;
  final String video;
  final List<int> likes;
  final List<int> dislikes;
  final List<int> bookmarks;
  final List<int> hide;
  final DateTime? createdAt;
  final bool follow;
  final FeedUser? user;

  MyFeedResult({
    required this.id,
    required this.description,
    required this.image,
    required this.video,
    required this.likes,
    required this.dislikes,
    required this.bookmarks,
    required this.hide,
    required this.createdAt,
    required this.follow,
    required this.user,
  });

  factory MyFeedResult.fromJson(Map<String, dynamic> json) {
    DateTime? parseCreatedAt(dynamic raw) {
      if (raw == null) return null;
      if (raw is String) {
        return DateTime.tryParse(raw);
      }
      if (raw is int) {
        // assume milliseconds since epoch
        return DateTime.fromMillisecondsSinceEpoch(raw);
      }
      if (raw is DateTime) return raw;
      return null;
    }

    List<int> toIntList(dynamic rawList) {
      if (rawList == null) return [];
      if (rawList is List) {
        return rawList.map<int>((e) {
          if (e is int) return e;
          if (e is String) return int.tryParse(e) ?? 0;
          return 0;
        }).toList();
      }
      return [];
    }

    return MyFeedResult(
      id: json['id'] ?? 0,
      description: (json['description'] ?? '').toString().trim(),
      image: (json['image'] ?? '').toString(),
      video: (json['video'] ?? '').toString(),
      likes: toIntList(json['likes']),
      dislikes: toIntList(json['dislikes']),
      bookmarks: toIntList(json['bookmarks']),
      hide: toIntList(json['hide']),
      createdAt: parseCreatedAt(json['created_at']),
      follow: json['follow'] ?? false,
      user: (json['user'] != null && json['user'] is Map<String, dynamic>)
          ? FeedUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'image': image,
      'video': video,
      'likes': likes,
      'dislikes': dislikes,
      'bookmarks': bookmarks,
      'hide': hide,
      'created_at': createdAt?.toIso8601String(),
      'follow': follow,
      'user': user?.toJson(),
    };
  }
}

class FeedUser {
  final int id;
  final String? name;
  final String? image;

  FeedUser({
    required this.id,
    this.name,
    this.image,
  });

  factory FeedUser.fromJson(Map<String, dynamic> json) {
    return FeedUser(
      id: json['id'] ?? 0,
      name: json['name']?.toString(),
      image: json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
    };
  }
}
