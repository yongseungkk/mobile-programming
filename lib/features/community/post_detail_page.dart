import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../../core/text_limits.dart';
import '../../core/validators.dart';
import '../auth/auth_repository.dart';
import 'post.dart';
import 'post_repository.dart';
import 'post_editor_page.dart';
import 'package:cooking/l10n/l10n.dart';

class PostDetailPage extends StatefulWidget {
  const PostDetailPage({
    super.key,
    required this.postId,
    required this.user,
    required this.repository,
  });
  final String postId;
  final AppUser user;
  final PostRepository repository;
  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  late Future<CommunityPost?> _post;

  /// 좋아요·즐겨찾기를 누르면 화면에 바로 반영한 글 (서버 응답 전)
  CommunityPost? _shown;

  /// 서버에서 마지막으로 받은 글. 댓글 수를 고칠 때 _shown이 없으면 이것을 바탕으로 한다.
  CommunityPost? _loaded;
  bool _busy = false;
  bool _toggling = false;
  String? _error;

  // 댓글
  final _comment = TextEditingController();
  List<PostComment>? _comments;
  String? _commentError;
  bool _sendingComment = false;
  final Set<String> _deletingComments = {};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _reload() {
    _shown = null;
    _post = widget.repository.get(widget.postId);
    _loadComments();
  }

  Future<void> _loadComments() async {
    if (_commentError != null) setState(() => _commentError = null);
    try {
      final items = await widget.repository.comments(widget.postId);
      if (mounted) setState(() => _comments = items);
    } catch (error) {
      if (mounted) setState(() => _commentError = failureMessage(error));
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleLike(CommunityPost post) async {
    if (_toggling) return;
    final next = !post.likedByMe;
    setState(() {
      _toggling = true;
      _shown = post.copyWith(
        likedByMe: next,
        likeCount: (post.likeCount + (next ? 1 : -1)).clamp(0, 1 << 31),
      );
    });
    try {
      await widget.repository.setLiked(post.id, next);
    } catch (error) {
      if (mounted) {
        setState(() => _shown = post);
        _snack(failureMessage(error));
      }
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _toggleBookmark(CommunityPost post) async {
    if (_toggling) return;
    final next = !post.bookmarkedByMe;
    setState(() {
      _toggling = true;
      _shown = post.copyWith(bookmarkedByMe: next);
    });
    try {
      await widget.repository.setBookmarked(post.id, next);
      if (mounted) _snack(next ? tr.postBookmarked : tr.postUnbookmarked);
    } catch (error) {
      if (mounted) {
        setState(() => _shown = post);
        _snack(failureMessage(error));
      }
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _sendComment() async {
    if (_sendingComment) return;
    final error = Validators.comment(_comment.text);
    if (error != null) {
      setState(() => _commentError = error);
      return;
    }
    setState(() {
      _sendingComment = true;
      _commentError = null;
    });
    try {
      final added = await widget.repository.addComment(
        widget.postId,
        _comment.text,
      );
      if (!mounted) return;
      _comment.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        _comments = [...?_comments, added];
        final shown = _shown ?? _loaded;
        if (shown != null) {
          _shown = shown.copyWith(commentCount: shown.commentCount + 1);
        }
      });
    } catch (error) {
      if (mounted) setState(() => _commentError = failureMessage(error));
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  Future<void> _deleteComment(PostComment comment) async {
    if (_deletingComments.contains(comment.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(tr.commentDeleteTitle),
        content: Text(tr.commentDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.commonCancel),
          ),
          TextButton(
            key: const Key('comment-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deletingComments.add(comment.id));
    try {
      await widget.repository.deleteComment(comment.id);
      if (!mounted) return;
      setState(() {
        _comments = [...?_comments]..removeWhere((c) => c.id == comment.id);
        final shown = _shown ?? _loaded;
        if (shown != null && shown.commentCount > 0) {
          _shown = shown.copyWith(commentCount: shown.commentCount - 1);
        }
      });
    } catch (error) {
      if (mounted) _snack(failureMessage(error));
    } finally {
      if (mounted) setState(() => _deletingComments.remove(comment.id));
    }
  }

  Future<void> _edit(CommunityPost post) async {
    final updated = await Navigator.of(context).push<CommunityPost>(
      MaterialPageRoute(
        builder: (_) =>
            PostEditorPage(repository: widget.repository, post: post),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _shown = null;
        _post = Future.value(updated);
        _error = null;
      });
    }
  }

  Future<void> _delete() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(tr.postDeleteTitle),
        content: Text(tr.postDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.postDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.repository.delete(widget.postId);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = failureMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CommunityPost?>(
    future: _post,
    builder: (context, snapshot) {
      final loaded = snapshot.connectionState == ConnectionState.done
          ? snapshot.data
          : null;
      _loaded = loaded;
      final post = _shown ?? loaded;
      return Scaffold(
        appBar: AppBar(
          title: Text(tr.postDetailTitle),
          actions: [
            if (post != null)
              IconButton(
                key: const Key('post-bookmark'),
                onPressed: _toggling ? null : () => _toggleBookmark(post),
                tooltip: post.bookmarkedByMe
                    ? tr.postBookmarkRemove
                    : tr.postBookmarkAdd,
                icon: Icon(
                  post.bookmarkedByMe ? Icons.bookmark : Icons.bookmark_border,
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: _body(snapshot, post),
      );
    },
  );

  Widget _body(AsyncSnapshot<CommunityPost?> snapshot, CommunityPost? post) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NoticeBox(failureMessage(snapshot.error!), error: true),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => setState(_reload),
                child: Text(tr.commonReload),
              ),
            ],
          ),
        ),
      );
    }
    if (post == null) return Center(child: Text(tr.postMissing));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                post.userId == widget.user.id
                    ? tr.communityMine
                    : tr.postDetailBadge,
                style: TextStyle(
                  color: AppTheme.green,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SelectableText(
                post.title,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  Text(post.authorName),
                  Text(
                    postDate(post.createdAt),
                    style: const TextStyle(color: Color(0xFF829078)),
                  ),
                  if (post.updatedAt.isAfter(post.createdAt))
                    Text(
                      tr.postEdited,
                      style: TextStyle(color: Color(0xFF829078)),
                    ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(),
              ),
              if (post.imageUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    post.imageUrl!,
                    key: const Key('post-image'),
                    fit: BoxFit.cover,
                    semanticLabel: tr.postPhoto,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 120,
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              SelectableText(
                post.body,
                style: const TextStyle(fontSize: 16, height: 1.9),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('post-like'),
                  onPressed: _toggling ? null : () => _toggleLike(post),
                  icon: Icon(
                    post.likedByMe ? Icons.favorite : Icons.favorite_border,
                    color: post.likedByMe ? const Color(0xFFD9534F) : null,
                    size: 18,
                  ),
                  label: Text(tr.postLikeCount(post.likeCount)),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 28),
                NoticeBox(_error!, error: true),
              ],
              if (post.userId == widget.user.id) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('edit-post'),
                      onPressed: _busy ? null : () => _edit(post),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(tr.commonEdit),
                    ),
                    TextButton.icon(
                      key: const Key('delete-post'),
                      onPressed: _busy ? null : _delete,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: Text(_busy ? tr.commonDeleting : tr.commonDelete),
                    ),
                  ],
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(),
              ),
              _commentsSection(post),
            ],
          ),
        ),
      ),
    );
  }

  Widget _commentsSection(CommunityPost post) {
    final comments = _comments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          // 서버 댓글 수 (최근 200개만 불러와도 전체 수를 보여 준다)
          tr.commentsTitle(
            post.commentCount > (comments?.length ?? 0)
                ? post.commentCount
                : comments?.length ?? 0,
          ),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (comments == null && _commentError == null)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (comments == null)
          Row(
            children: [
              Expanded(child: Text(tr.commentLoadError)),
              TextButton(
                onPressed: _loadComments,
                child: Text(tr.commonReload),
              ),
            ],
          )
        else if (comments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              tr.commentEmpty,
              style: const TextStyle(color: Color(0xFF829078)),
            ),
          )
        else
          for (final comment in comments)
            ListTile(
              key: ValueKey('comment-${comment.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${comment.authorName} · ${postDate(comment.createdAt)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF829078)),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SelectableText(
                  comment.body,
                  style: const TextStyle(fontSize: 15, height: 1.6),
                ),
              ),
              trailing: comment.userId == widget.user.id
                  ? IconButton(
                      key: Key('comment-delete-${comment.id}'),
                      tooltip: tr.commonDelete,
                      onPressed: _deletingComments.contains(comment.id)
                          ? null
                          : () => _deleteComment(comment),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    )
                  : null,
            ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('comment-input'),
                controller: _comment,
                enabled: !_sendingComment,
                inputFormatters: [RuneLimitFormatter(1000)],
                buildCounter: runeCounter(_comment, 1000),
                onChanged: (_) => setState(() {}),
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(hintText: tr.commentHint),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('comment-send'),
              onPressed: _sendingComment ? null : _sendComment,
              child: Text(tr.commentSend),
            ),
          ],
        ),
        // 입력칸 밑에 두면 글자 수 표시와 겹쳐 잘려서 따로 한 줄로 보여 준다.
        if (comments != null && _commentError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _commentError!,
              key: const Key('comment-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
