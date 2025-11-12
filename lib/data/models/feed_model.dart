class FeedModel {
  final List<dynamic> user;
  final List<dynamic> banners;
  final List<CategoryDict> categoryDict;
  final List<FeedResult> results;
  final bool status;
  final bool next;

  FeedModel({
    required this.user,
    required this.banners,
    required this.categoryDict,
    required this.results,
    required this.status,
    required this.next,
  });

  factory FeedModel.fromJson(Map<String, dynamic> json) {
    return FeedModel(
      user: json['user'] ?? [],
      banners: json['banners'] ?? [],
      categoryDict:
          (json['category_dict'] as List?)
              ?.map((e) => CategoryDict.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      results:
          (json['results'] as List?)
              ?.map((e) => FeedResult.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      status: json['status'] ?? false,
      next: json['next'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user,
      'banners': banners,
      'category_dict': categoryDict.map((e) => e.toJson()).toList(),
      'results': results.map((e) => e.toJson()).toList(),
      'status': status,
      'next': next,
    };
  }
}

class CategoryDict {
  final String id;
  final String title;

  CategoryDict({required this.id, required this.title});

  factory CategoryDict.fromJson(Map<String, dynamic> json) {
    return CategoryDict(id: json['id'] ?? '', title: json['title'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title};
  }
}

class FeedResult {
  final int id;
  final String description;
  final String image;
  final String video;
  final List<int> likes;
  final List<int> dislikes;
  final List<int> bookmarks;
  final List<int> hide;
  final String createdAt;
  final bool follow;
  final FeedUser user;

  FeedResult({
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

  factory FeedResult.fromJson(Map<String, dynamic> json) {
    return FeedResult(
      id: json['id'] ?? 0,
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      video: json['video'] ?? '',
      likes: List<int>.from(json['likes'] ?? []),
      dislikes: List<int>.from(json['dislikes'] ?? []),
      bookmarks: List<int>.from(json['bookmarks'] ?? []),
      hide: List<int>.from(json['hide'] ?? []),
      createdAt: json['created_at'] ?? '',
      follow: json['follow'] ?? false,
      user: FeedUser.fromJson(json['user'] ?? {}),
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
      'created_at': createdAt,
      'follow': follow,
      'user': user.toJson(),
    };
  }
}

class FeedUser {
  final int id;
  final String name;
  final String? image;

  FeedUser({required this.id, required this.name, this.image});

  factory FeedUser.fromJson(Map<String, dynamic> json) {
    return FeedUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'image': image};
  }
}
