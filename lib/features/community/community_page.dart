import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../auth/auth_repository.dart';
import 'post.dart';
import 'post_repository.dart';
import 'post_detail_page.dart';
import 'post_editor_page.dart';
import 'package:cooking/l10n/l10n.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({
    super.key,
    required this.user,
    required this.authRepository,
    required this.postRepository,
  });
  final AppUser user;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final List<CommunityPost> _posts = [];
  bool _loading = false;
  bool _more = true;
  bool _signingOut = false;
  String? _error;
  bool _retryReset = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reset = true}) async {
    if (_loading) return;
    _retryReset = reset;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await widget.postRepository.list(
        offset: reset ? 0 : _posts.length,
      );
      if (!mounted) return;
      setState(() {
        if (reset) _posts.clear();
        final seen = _posts.map((p) => p.id).toSet();
        _posts.addAll(items.where((p) => seen.add(p.id)));
        _more = items.length == 20;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = failureMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _newPost() async {
    final saved = await Navigator.of(context).push<CommunityPost>(
      MaterialPageRoute(
        builder: (_) => PostEditorPage(repository: widget.postRepository),
      ),
    );
    if (saved != null && mounted) await _load();
  }

  Future<void> _openPost(CommunityPost post) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PostDetailPage(
          postId: post.id,
          user: widget.user,
          repository: widget.postRepository,
        ),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _signOut() async {
    if (_signingOut) return;
    setState(() {
      _signingOut = true;
    });
    try {
      await widget.authRepository.signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failureMessage(error))));
      }
    } finally {
      if (mounted) {
        setState(() {
          _signingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const CookingBrand(),
      actions: [
        IconButton(
          key: const Key('logout'),
          onPressed: _signingOut ? null : _signOut,
          tooltip: tr.commonLogout,
          icon: const Icon(Icons.logout),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
            itemCount: _posts.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) return _header();
              if (index == _posts.length + 1) return _footer();
              final post = _posts[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  margin: EdgeInsets.zero,
                  child: InkWell(
                    onTap: () => _openPost(post),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (post.imageUrl != null)
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.network(
                              post.imageUrl!,
                              fit: BoxFit.cover,
                              semanticLabel: tr.postPhoto,
                              errorBuilder: (_, _, _) => const ColoredBox(
                                color: Color(0xFFE9EEDC),
                                child: Center(
                                  child: Icon(Icons.broken_image_outlined),
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 19,
                                  height: 1.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                post.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  height: 1.7,
                                  color: Color(0xFF718071),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 12,
                                runSpacing: 5,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    post.authorName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    postDate(post.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF859180),
                                    ),
                                  ),
                                  if (post.userId == widget.user.id)
                                    Text(
                                      tr.communityMine,
                                      style: TextStyle(
                                        color: AppTheme.green,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  _Count(
                                    icon: post.likedByMe
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    count: post.likeCount,
                                    label: tr.postLike,
                                  ),
                                  _Count(
                                    icon: Icons.chat_bubble_outline,
                                    count: post.commentCount,
                                    label: tr.fieldComment,
                                  ),
                                  if (post.bookmarkedByMe)
                                    Icon(
                                      Icons.bookmark,
                                      size: 15,
                                      color: AppTheme.green,
                                      semanticLabel: tr.postBookmarkAdd,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  Widget _header() => Padding(
    padding: const EdgeInsets.only(bottom: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr.communityGreeting(widget.user.displayName),
          style: const TextStyle(color: Color(0xFF768574)),
        ),
        const SizedBox(height: 14),
        Text(
          tr.communityTitle,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr.communitySubtitle,
          style: TextStyle(height: 1.8, color: Color(0xFF718071)),
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFE9EEDC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Wrap(
            spacing: 24,
            runSpacing: 18,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr.communityPromptTitle,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 8),
                  Text(
                    tr.communityPromptBody,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.7,
                      color: Color(0xFF617456),
                    ),
                  ),
                ],
              ),
              FilledButton.icon(
                key: const Key('new-post'),
                onPressed: _newPost,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(tr.communityWrite),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          tr.communityFeedTitle,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
  Widget _footer() => Column(
    children: [
      if (_error != null) ...[
        NoticeBox(_error!, error: true),
        const SizedBox(height: 12),
        OutlinedButton(
          key: const Key('retry-posts'),
          onPressed: _loading ? null : () => _load(reset: _retryReset),
          child: Text(tr.commonReload),
        ),
      ] else if (_posts.isEmpty && !_loading)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const Icon(
                Icons.restaurant_menu,
                size: 48,
                color: Color(0xFF9DAF8D),
              ),
              const SizedBox(height: 20),
              Text(
                tr.communityEmptyTitle,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                tr.communityEmptyBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF718071)),
              ),
            ],
          ),
        ),
      if (_loading)
        const Padding(
          padding: EdgeInsets.all(28),
          child: CircularProgressIndicator(),
        ),
      if (!_loading && _error == null && _more && _posts.isNotEmpty)
        OutlinedButton(
          key: const Key('load-more'),
          onPressed: () => _load(reset: false),
          child: Text(tr.communityLoadMore),
        ),
    ],
  );
}

/// 글 목록의 좋아요·댓글 수
class _Count extends StatelessWidget {
  const _Count({required this.icon, required this.count, required this.label});
  final IconData icon;
  final int count;
  final String label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label $count',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF859180)),
        const SizedBox(width: 3),
        Text(
          '$count',
          style: const TextStyle(fontSize: 12, color: Color(0xFF859180)),
        ),
      ],
    ),
  );
}
