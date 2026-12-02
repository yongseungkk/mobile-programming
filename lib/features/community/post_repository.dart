import 'post.dart';

abstract interface class PostRepository {
  Future<List<CommunityPost>> list({int offset = 0, int limit = 20});
  Future<CommunityPost?> get(String id);
  Future<CommunityPost> create({
    required String requestId,
    required String title,
    required String body,
    PostImage? image,
  });

  /// [image]를 주면 사진을 바꾸고, [removeImage]가 true면 사진을 지운다.
  Future<CommunityPost> update(
    String id, {
    required String title,
    required String body,
    PostImage? image,
    bool removeImage = false,
  });
  Future<void> delete(String id);

  // 좋아요 · 즐겨찾기
  Future<void> setLiked(String postId, bool liked);
  Future<void> setBookmarked(String postId, bool bookmarked);

  /// 내가 즐겨찾기한 글 (최근에 즐겨찾기한 순)
  Future<List<CommunityPost>> bookmarked();

  /// 마이페이지 숫자: 즐겨찾기한 글 수, 내가 쓴 글 수
  Future<({int saved, int written})> myCounts();

  // 댓글: 쓰기, 내 댓글 삭제 (수정·답글 없음)
  Future<List<PostComment>> comments(String postId);
  Future<PostComment> addComment(String postId, String body);
  Future<void> deleteComment(String commentId);
}
