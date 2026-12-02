import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/failures.dart';
import '../../core/validators.dart';
import 'post.dart';
import 'post_repository.dart';
import 'package:cooking/l10n/l10n.dart';

class SupabasePostRepository implements PostRepository {
  SupabasePostRepository(this.client);
  final SupabaseClient client;

  /// 사진 저장소 이름 (supabase/schema.sql과 같아야 한다)
  static const imageBucket = 'community-images';

  /// 사진 주소가 유효한 시간(초). 6시간.
  static const _signedUrlSeconds = 6 * 60 * 60;

  /// 남은 시간이 이보다 짧으면 새 주소를 받는다.
  static const _signedUrlRefreshBefore = Duration(minutes: 30);

  /// 사진 경로 → (주소, 만료 시각). 같은 주소를 다시 써서 사진을 매번 새로 받지 않게 한다.
  final Map<String, ({String url, DateTime expires})> _signedUrls = {};
  DateTime Function() now = DateTime.now;

  /// 주소를 받아 둔 계정. 계정이 바뀌면(로그아웃 후 다른 계정) 기억한 주소를 버린다.
  String? _signedUrlsUser;

  // like_count 등은 schema.sql의 계산 열(함수)이다.
  static const _columns =
      'id,user_id,author_name,title,body,image_path,created_at,updated_at,'
      'like_count,comment_count,liked_by_me,bookmarked_by_me';
  static const _commentColumns =
      'id,post_id,user_id,author_name,body,created_at';

  User _requireUser() {
    final user = client.auth.currentUser;
    if (user == null) throw AppFailure(tr.errLoginRequired);
    return user;
  }

  void _validate(String title, String body) {
    final error = Validators.title(title) ?? Validators.body(body);
    if (error != null) throw AppFailure(error);
  }

  String _authorName(User user) {
    final rawName = user.userMetadata?['display_name'];
    return rawName is String && rawName.trim().isNotEmpty
        ? String.fromCharCodes(rawName.trim().runes.take(30))
        : tr.anonymousNeighbor;
  }

  /// 사진이 있는 글에 화면용 서명 주소를 붙인다. 실패해도 글은 보여 준다.
  Future<List<CommunityPost>> _withImageUrls(List<CommunityPost> posts) async {
    final userId = client.auth.currentUser?.id;
    if (userId != _signedUrlsUser) {
      _signedUrls.clear();
      _signedUrlsUser = userId;
    }
    final fresh = now().add(_signedUrlRefreshBefore);
    final paths = {
      for (final post in posts)
        if (post.imagePath case final path?)
          if (!(_signedUrls[path]?.expires.isAfter(fresh) ?? false)) path,
    }.toList();
    if (paths.isNotEmpty) {
      try {
        final signed = await client.storage
            .from(imageBucket)
            .createSignedUrlsResult(paths, _signedUrlSeconds);
        final expires = now().add(const Duration(seconds: _signedUrlSeconds));
        for (final s in signed) {
          if (s case SignedUrlSuccess(:final path, :final signedUrl)) {
            _signedUrls[path] = (url: signedUrl, expires: expires);
          }
        }
      } catch (_) {
        // 주소를 못 받아도 글은 보여 준다(사진만 빠진다).
      }
    }
    return [
      for (final post in posts)
        switch (_signedUrls[post.imagePath]) {
          final cached? => post.copyWith(imageUrl: cached.url),
          null => post,
        },
    ];
  }

  Future<String> _upload(User user, PostImage image) async {
    if (image.bytes.length > PostImage.maxBytes) {
      throw AppFailure(tr.postImageTooLarge);
    }
    final path = '${user.id}/${const Uuid().v4()}.${image.extension}';
    await client.storage
        .from(imageBucket)
        .uploadBinary(
          path,
          Uint8List.fromList(image.bytes),
          fileOptions: FileOptions(contentType: image.contentType),
        );
    return path;
  }

  /// 더 쓰지 않는 사진 파일을 지운다. 실패해도 글 작업은 성공으로 본다.
  Future<void> _removeImage(String? path) async {
    if (path == null) return;
    try {
      await client.storage.from(imageBucket).remove([path]);
    } catch (_) {}
  }

  @override
  Future<List<CommunityPost>> list({int offset = 0, int limit = 20}) =>
      guard(() async {
        _requireUser();
        if (offset < 0 || limit < 1 || limit > 100) {
          throw AppFailure(tr.errInvalidRange);
        }
        final data = await client
            .from('community_posts')
            .select(_columns)
            .order('created_at', ascending: false)
            .order('id', ascending: false)
            .range(offset, offset + limit - 1);
        return _withImageUrls(data.map(CommunityPost.fromJson).toList());
      });

  @override
  Future<CommunityPost?> get(String id) => guard(() async {
    _requireUser();
    final data = await client
        .from('community_posts')
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return (await _withImageUrls([CommunityPost.fromJson(data)])).single;
  });

  @override
  Future<CommunityPost> create({
    required String requestId,
    required String title,
    required String body,
    PostImage? image,
  }) => guard(
    () async {
      final user = _requireUser();
      _validate(title, body);
      final imagePath = image == null ? null : await _upload(user, image);
      try {
        return await _insert(user, requestId, title, body, imagePath);
      } catch (_) {
        // 글 저장이 실패하면 방금 올린 사진도 지운다(저장소에 남지 않게).
        await _removeImage(imagePath);
        rethrow;
      }
    },
    timeout: image == null ? const Duration(seconds: 20) : photoRequestTimeout,
  );

  Future<CommunityPost> _insert(
    User user,
    String requestId,
    String title,
    String body,
    String? imagePath,
  ) async {
    final rows = await client
        .from('community_posts')
        .upsert(
          {
            'user_id': user.id,
            'client_request_id': requestId,
            'author_name': _authorName(user),
            'title': title.trim(),
            'body': body.trim(),
            'image_path': ?imagePath,
          },
          onConflict: 'user_id,client_request_id',
          ignoreDuplicates: true,
        )
        .select(_columns);
    if (rows.isNotEmpty) {
      return (await _withImageUrls([
        CommunityPost.fromJson(rows.single),
      ])).single;
    }
    // The first attempt may have committed before its response was lost.
    final data = await client
        .from('community_posts')
        .select(_columns)
        .eq('user_id', user.id)
        .eq('client_request_id', requestId)
        .single();
    final existing = CommunityPost.fromJson(data);
    if (imagePath != null && existing.imagePath != imagePath) {
      // 첫 시도에서 이미 사진이 붙었으니 이번에 올린 사진은 지운다.
      await _removeImage(imagePath);
    }
    if (existing.title != title.trim() || existing.body != body.trim()) {
      return update(existing.id, title: title, body: body);
    }
    return (await _withImageUrls([existing])).single;
  }

  @override
  Future<CommunityPost> update(
    String id, {
    required String title,
    required String body,
    PostImage? image,
    bool removeImage = false,
  }) => guard(
    () async {
      final user = _requireUser();
      _validate(title, body);
      final changesImage = image != null || removeImage;
      String? oldPath;
      if (changesImage) {
        final old = await client
            .from('community_posts')
            .select('image_path')
            .eq('id', id)
            .eq('user_id', user.id)
            .single();
        oldPath = old['image_path'] as String?;
      }
      final newPath = image == null ? null : await _upload(user, image);
      final Map<String, dynamic> data;
      try {
        data = await client
            .from('community_posts')
            .update({
              'title': title.trim(),
              'body': body.trim(),
              if (changesImage) 'image_path': newPath,
            })
            .eq('id', id)
            .eq('user_id', user.id)
            .select(_columns)
            .single();
      } catch (_) {
        await _removeImage(newPath);
        rethrow;
      }
      if (changesImage && oldPath != newPath) await _removeImage(oldPath);
      return (await _withImageUrls([CommunityPost.fromJson(data)])).single;
    },
    timeout: image == null ? const Duration(seconds: 20) : photoRequestTimeout,
  );

  @override
  Future<void> delete(String id) => guard(() async {
    final user = _requireUser();
    final rows = await client
        .from('community_posts')
        .delete()
        .eq('id', id)
        .eq('user_id', user.id)
        .select('id,image_path');
    if (rows.isEmpty) throw AppFailure(tr.errPostDeleteDenied);
    await _removeImage(rows.single['image_path'] as String?);
  });

  @override
  Future<void> setLiked(String postId, bool liked) =>
      _toggle('community_likes', postId, liked);

  @override
  Future<void> setBookmarked(String postId, bool bookmarked) =>
      _toggle('community_bookmarks', postId, bookmarked);

  Future<void> _toggle(String table, String postId, bool on) => guard(() async {
    final user = _requireUser();
    if (on) {
      // 이미 눌러 둔 상태면 그대로 둔다.
      await client
          .from(table)
          .upsert(
            {'post_id': postId, 'user_id': user.id},
            onConflict: 'post_id,user_id',
            ignoreDuplicates: true,
          );
    } else {
      await client
          .from(table)
          .delete()
          .eq('post_id', postId)
          .eq('user_id', user.id);
    }
  });

  @override
  Future<List<CommunityPost>> bookmarked() => guard(() async {
    final user = _requireUser();
    final marks = await client
        .from('community_bookmarks')
        .select('post_id')
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(100);
    final ids = [for (final m in marks) m['post_id'] as String];
    if (ids.isEmpty) return const [];
    final data = await client
        .from('community_posts')
        .select(_columns)
        .inFilter('id', ids);
    final byId = {
      for (final post in data.map(CommunityPost.fromJson)) post.id: post,
    };
    return _withImageUrls([
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ]);
  });

  @override
  Future<({int saved, int written})> myCounts() => guard(() async {
    final user = _requireUser();
    final saved = await client
        .from('community_bookmarks')
        .select('post_id')
        .eq('user_id', user.id)
        .count(CountOption.exact);
    final written = await client
        .from('community_posts')
        .select('id')
        .eq('user_id', user.id)
        .count(CountOption.exact);
    return (saved: saved.count, written: written.count);
  });

  @override
  Future<List<PostComment>> comments(String postId) => guard(() async {
    _requireUser();
    final data = await client
        .from('community_comments')
        .select(_commentColumns)
        .eq('post_id', postId)
        // 최근 200개를 받아 오래된 순으로 보여 준다(새 댓글이 빠지지 않게).
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .limit(200);
    return data.map(PostComment.fromJson).toList().reversed.toList();
  });

  @override
  Future<PostComment> addComment(String postId, String body) => guard(() async {
    final user = _requireUser();
    final error = Validators.comment(body);
    if (error != null) throw AppFailure(error);
    final data = await client
        .from('community_comments')
        .insert({
          'post_id': postId,
          'user_id': user.id,
          'author_name': _authorName(user),
          'body': body.trim(),
        })
        .select(_commentColumns)
        .single();
    return PostComment.fromJson(data);
  });

  @override
  Future<void> deleteComment(String commentId) => guard(() async {
    final user = _requireUser();
    final rows = await client
        .from('community_comments')
        .delete()
        .eq('id', commentId)
        .eq('user_id', user.id)
        .select('id');
    if (rows.isEmpty) throw AppFailure(tr.errCommentDeleteDenied);
  });
}
