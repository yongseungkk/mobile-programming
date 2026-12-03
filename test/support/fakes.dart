import 'dart:async';
import 'package:cooking/core/failures.dart';
import 'package:cooking/features/auth/auth_repository.dart';
import 'package:cooking/features/community/post.dart';
import 'package:cooking/features/community/post_repository.dart';

const testUser = AppUser(
  id: 'user-a',
  email: 'cook@example.com',
  displayName: '도원',
);

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : _user = user;
  AppUser? _user;
  final changes = StreamController<AppUser?>.broadcast(sync: true);
  String? loginError;
  bool confirmEmail = true;
  int loginCalls = 0;
  int signupCalls = 0;
  Completer<void>? loginWait;

  /// 마지막으로 로그인·가입에 쓴 이메일(아이디는 내부 이메일로 바뀐 값).
  String? lastEmail;
  String? signupError;
  @override
  AppUser? get currentUser => _user;
  @override
  Stream<AppUser?> get authStateChanges => changes.stream;
  void setUser(AppUser? user) {
    _user = user;
    changes.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    loginCalls++;
    lastEmail = email;
    if (loginWait != null) await loginWait!.future;
    if (loginError != null) throw AppFailure(loginError!);
    setUser(testUser);
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    signupCalls++;
    lastEmail = email;
    if (signupError != null) throw AppFailure(signupError!);
    if (confirmEmail) return false;
    setUser(testUser);
    return true;
  }

  @override
  Future<void> resendSignup(String email) async {}
  @override
  Future<void> signOut() async {
    setUser(null);
  }

  int renameCalls = 0;
  String? renameError;
  @override
  Future<AppUser> updateDisplayName(String displayName) async {
    renameCalls++;
    if (renameError != null) throw AppFailure(renameError!);
    final current = _user ?? testUser;
    final next = AppUser(
      id: current.id,
      email: current.email,
      displayName: displayName.trim(),
    );
    setUser(next);
    return next;
  }

  /// 로그인 상태면 가짜 토큰, 로그아웃 상태면 null.
  @override
  Future<String?> accessToken() async => _user == null ? null : 'test-token';
}

class FakePostRepository implements PostRepository {
  final List<CommunityPost> posts = [];
  String? listError;
  String? saveError;
  int createCalls = 0;
  Completer<void>? saveWait;
  CommunityPost seed({
    String id = 'post-a',
    String owner = 'user-a',
    String title = '두부로 만든 한 끼',
  }) {
    final post = CommunityPost(
      id: id,
      userId: owner,
      authorName: '도원',
      title: title,
      body: '두부를 노릇하게 구웠어요.',
      createdAt: DateTime.utc(2026, 11, 16),
      updatedAt: DateTime.utc(2026, 11, 16),
    );
    posts.add(post);
    return post;
  }

  @override
  Future<List<CommunityPost>> list({int offset = 0, int limit = 20}) async {
    if (listError != null) throw AppFailure(listError!);
    return posts.skip(offset).take(limit).map(_decorate).toList();
  }

  @override
  Future<CommunityPost?> get(String id) async {
    final post = posts.where((p) => p.id == id).firstOrNull;
    return post == null ? null : _decorate(post);
  }

  @override
  Future<CommunityPost> create({
    required String requestId,
    required String title,
    required String body,
    PostImage? image,
  }) async {
    createCalls++;
    if (saveWait != null) await saveWait!.future;
    if (saveError != null) throw AppFailure(saveError!);
    final post = CommunityPost(
      id: 'new-$createCalls',
      userId: 'user-a',
      authorName: '도원',
      title: title.trim(),
      body: body.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    posts.insert(0, post);
    return post;
  }

  @override
  Future<CommunityPost> update(
    String id, {
    required String title,
    required String body,
    PostImage? image,
    bool removeImage = false,
  }) async {
    if (saveError != null) throw AppFailure(saveError!);
    final old = posts.firstWhere((p) => p.id == id);
    final post = CommunityPost(
      id: old.id,
      userId: old.userId,
      authorName: old.authorName,
      title: title.trim(),
      body: body.trim(),
      createdAt: old.createdAt,
      updatedAt: DateTime.now(),
    );
    posts[posts.indexOf(old)] = post;
    return post;
  }

  @override
  Future<void> delete(String id) async {
    if (saveError != null) throw AppFailure(saveError!);
    posts.removeWhere((p) => p.id == id);
  }

  // 좋아요 · 즐겨찾기 · 댓글 (메모리)
  final Set<String> liked = {};
  final List<String> bookmarks = [];
  final List<PostComment> commentList = [];
  int _commentSeq = 0;

  CommunityPost _decorate(CommunityPost p) => p.copyWith(
    likeCount: liked.contains(p.id) ? 1 : 0,
    likedByMe: liked.contains(p.id),
    bookmarkedByMe: bookmarks.contains(p.id),
    commentCount: commentList.where((c) => c.postId == p.id).length,
  );

  /// 좋아요·즐겨찾기·댓글·숫자 요청을 실패시키는 스위치 (오류 상황 테스트용)
  String? toggleError;
  String? commentError;
  String? countsError;

  @override
  Future<void> setLiked(String postId, bool on) async {
    if (toggleError != null) throw AppFailure(toggleError!);
    on ? liked.add(postId) : liked.remove(postId);
  }

  @override
  Future<void> setBookmarked(String postId, bool on) async {
    if (toggleError != null) throw AppFailure(toggleError!);
    bookmarks.remove(postId);
    if (on) bookmarks.insert(0, postId);
  }

  @override
  Future<List<CommunityPost>> bookmarked() async => [
    for (final id in bookmarks)
      ...posts.where((p) => p.id == id).map(_decorate),
  ];

  @override
  Future<({int saved, int written})> myCounts() async {
    if (countsError != null) throw AppFailure(countsError!);
    return (
      saved: bookmarks.length,
      written: posts.where((p) => p.userId == testUser.id).length,
    );
  }

  @override
  Future<List<PostComment>> comments(String postId) async =>
      commentList.where((c) => c.postId == postId).toList();

  @override
  Future<PostComment> addComment(String postId, String body) async {
    if (commentError != null) throw AppFailure(commentError!);
    final comment = PostComment(
      id: 'comment-${++_commentSeq}',
      postId: postId,
      userId: testUser.id,
      authorName: testUser.displayName,
      body: body.trim(),
      createdAt: DateTime.utc(2026, 11, 17),
    );
    commentList.add(comment);
    return comment;
  }

  @override
  Future<void> deleteComment(String commentId) async {
    commentList.removeWhere((c) => c.id == commentId);
  }
}
