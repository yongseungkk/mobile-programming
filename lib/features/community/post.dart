class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.imagePath,
    this.imageUrl,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.bookmarkedByMe = false,
  });
  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
    id: json['id'] as String,
    userId: json['user_id'] as String,
    authorName: json['author_name'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
    updatedAt: DateTime.parse(json['updated_at'] as String).toUtc(),
    imagePath: json['image_path'] as String?,
    likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
    commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
    likedByMe: json['liked_by_me'] as bool? ?? false,
    bookmarkedByMe: json['bookmarked_by_me'] as bool? ?? false,
  );
  final String id;
  final String userId;
  final String authorName;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 사진 저장소(community-images) 안의 경로. 사진이 없으면 null.
  final String? imagePath;

  /// 화면에 보여 줄 사진 주소(잠깐만 쓸 수 있는 서명 주소). 사진이 없으면 null.
  final String? imageUrl;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;
  final bool bookmarkedByMe;

  CommunityPost copyWith({
    String? imageUrl,
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
    bool? bookmarkedByMe,
  }) => CommunityPost(
    id: id,
    userId: userId,
    authorName: authorName,
    title: title,
    body: body,
    createdAt: createdAt,
    updatedAt: updatedAt,
    imagePath: imagePath,
    imageUrl: imageUrl ?? this.imageUrl,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    likedByMe: likedByMe ?? this.likedByMe,
    bookmarkedByMe: bookmarkedByMe ?? this.bookmarkedByMe,
  );
}

class PostComment {
  const PostComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.authorName,
    required this.body,
    required this.createdAt,
  });
  factory PostComment.fromJson(Map<String, dynamic> json) => PostComment(
    id: json['id'] as String,
    postId: json['post_id'] as String,
    userId: json['user_id'] as String,
    authorName: json['author_name'] as String,
    body: json['body'] as String,
    createdAt: DateTime.parse(json['created_at'] as String).toUtc(),
  );
  final String id;
  final String postId;
  final String userId;
  final String authorName;
  final String body;
  final DateTime createdAt;
}

/// 글에 올릴 사진 1장. 바이트와 형식(jpg/png/webp)을 함께 들고 다닌다.
class PostImage {
  const PostImage(this.bytes, this.extension);
  final List<int> bytes;

  /// 'jpg' | 'png' | 'webp'
  final String extension;

  String get contentType => switch (extension) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };

  /// 사진 형식을 파일 앞부분으로 알아낸다. 지원하지 않는 형식이면 null.
  static String? detectExtension(List<int> bytes) {
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }
    return null;
  }

  /// 저장소 한도와 같은 5MB.
  static const maxBytes = 5 * 1024 * 1024;
}
