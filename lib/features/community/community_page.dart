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

  // 로그아웃은 2026-12-07 디자인대로 마이페이지 아래 [로그아웃]으로 옮겼다(설정에도 있음).

  // FreshPlate 디자인(2026-12-07, PDF 9쪽): 제목 + [글쓰기], [전체 글]/[내 글], 표(제목·작성자·날짜·좋아요).
  // 좁은 화면은 표 대신 한 줄 요약 목록. 페이지 번호 대신 지금처럼 [더 보기].
  bool _mineOnly = false;

  String _shortDate(DateTime time) {
    final d = time.toLocal();
    return '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final wide = AppTheme.isWide(context);
    final shown = _mineOnly
        ? _posts.where((p) => p.userId == widget.user.id).toList()
        : _posts;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              wide ? 36 : 16,
              wide ? 28 : 16,
              wide ? 36 : 16,
              48,
            ),
            children: [
              PageHeader(
                title: tr.communityTitle,
                subtitle: tr.communityGreeting(widget.user.displayName),
                trailing: SizedBox(
                  width: wide ? 200 : 140,
                  child: FilledButton(
                    key: const Key('new-post'),
                    onPressed: _newPost,
                    child: Text(tr.communityWrite),
                  ),
                ),
              ),
              Wrap(
                spacing: 12,
                children: [
                  _tab(tr.communityAllPosts, !_mineOnly, false),
                  _tab(tr.communityMyPosts, _mineOnly, true),
                ],
              ),
              const SizedBox(height: 18),
              if (shown.isNotEmpty)
                Card(
                  clipBehavior: Clip.antiAlias,
                  // 표는 목록이 실제로 받은 폭이 넉넉할 때만. 좁으면(TB301FU 가로 등) 제목이 잘리고
                  // 댓글 수와 작성자가 붙어 보여 한 줄짜리 목록으로 바꾼다 (2026-12-08).
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final table = box.maxWidth >= 800;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (table) _tableHeader(),
                          for (final post in shown)
                            table ? _tableRow(post) : _compactRow(post),
                        ],
                      );
                    },
                  ),
                )
              else if (_mineOnly && !_loading && _error == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    tr.communityNoMine,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                ),
              const SizedBox(height: 20),
              _footer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(String label, bool selected, bool mine) => SizedBox(
    height: 42,
    child: OutlinedButton(
      onPressed: () => setState(() => _mineOnly = mine),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(122, 42),
        backgroundColor: selected ? AppTheme.greenSoft : Colors.white,
        foregroundColor: selected ? AppTheme.green : AppTheme.muted,
        side: BorderSide(color: selected ? AppTheme.green : AppTheme.line),
        textStyle: TextStyle(
          fontSize: 14,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      child: Semantics(selected: selected, child: Text(label)),
    ),
  );

  static const _authorWidth = 160.0, _dateWidth = 100.0, _likeWidth = 150.0;

  Widget _tableHeader() {
    const style = TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
    return Container(
      color: const Color(0xFFF0F0F0),
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
      child: Row(
        children: [
          Expanded(child: Text(tr.fieldTitle, style: style)),
          SizedBox(
            width: _authorWidth,
            child: Text(tr.communityColAuthor, style: style),
          ),
          SizedBox(
            width: _dateWidth,
            child: Text(tr.communityColDate, style: style),
          ),
          SizedBox(
            width: _likeWidth,
            child: Text(tr.postLike, style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }

  /// 표 한 줄: 제목(사진·댓글·즐겨찾기 표시), 작성자, 날짜, 좋아요 칸.
  Widget _tableRow(CommunityPost post) => InkWell(
    onTap: () => _openPost(post),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    post.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                ..._titleMarks(post),
              ],
            ),
          ),
          SizedBox(
            width: _authorWidth,
            child: Text(
              post.authorName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.muted),
            ),
          ),
          SizedBox(
            width: _dateWidth,
            child: Text(
              _shortDate(post.createdAt),
              style: const TextStyle(color: AppTheme.muted),
            ),
          ),
          SizedBox(
            width: _likeWidth,
            child: Center(child: _LikeBox(post: post)),
          ),
        ],
      ),
    ),
  );

  /// 좁은 화면: 제목, 아래 줄에 작성자·날짜·좋아요.
  Widget _compactRow(CommunityPost post) => InkWell(
    onTap: () => _openPost(post),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  post.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              ..._titleMarks(post),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${post.authorName} · ${_shortDate(post.createdAt)}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.muted),
                ),
              ),
              _LikeBox(post: post),
            ],
          ),
        ],
      ),
    ),
  );

  List<Widget> _titleMarks(CommunityPost post) => [
    if (post.imageUrl != null) ...[
      const SizedBox(width: 8),
      Icon(
        Icons.photo_outlined,
        size: 16,
        color: AppTheme.muted,
        semanticLabel: tr.postPhoto,
      ),
    ],
    if (post.commentCount > 0) ...[
      const SizedBox(width: 8),
      _Count(
        icon: Icons.chat_bubble_outline,
        count: post.commentCount,
        label: tr.fieldComment,
      ),
    ],
    if (post.userId == widget.user.id) ...[
      const SizedBox(width: 8),
      Text(
        tr.communityMine,
        style: const TextStyle(
          color: AppTheme.green,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
    if (post.bookmarkedByMe) ...[
      const SizedBox(width: 6),
      Icon(
        Icons.bookmark,
        size: 15,
        color: AppTheme.green,
        semanticLabel: tr.postBookmarkAdd,
      ),
    ],
  ];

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
                color: AppTheme.muted,
              ),
              const SizedBox(height: 20),
              Text(
                tr.communityEmptyTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr.communityEmptyBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.muted),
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
        SizedBox(
          width: 200,
          child: OutlinedButton(
            key: const Key('load-more'),
            onPressed: () => _load(reset: false),
            child: Text(tr.communityLoadMore),
          ),
        ),
    ],
  );
}

/// 좋아요 칸: 하트 + 숫자. 내가 누른 글은 연초록 바탕·초록 테두리(디자인 9쪽).
class _LikeBox extends StatelessWidget {
  const _LikeBox({required this.post});
  final CommunityPost post;
  @override
  Widget build(BuildContext context) {
    final liked = post.likedByMe;
    return Semantics(
      label: '${tr.postLike} ${post.likeCount}',
      excludeSemantics: true,
      child: Container(
        width: 124,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: liked ? AppTheme.greenSoft : Colors.white,
          border: Border.all(color: liked ? AppTheme.green : AppTheme.line),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        child: Row(
          children: [
            Icon(
              liked ? Icons.favorite : Icons.favorite_border,
              size: 20,
              color: liked ? AppTheme.green : AppTheme.muted,
            ),
            const SizedBox(width: 12),
            Text(
              '${post.likeCount}',
              style: TextStyle(
                fontWeight: liked ? FontWeight.w700 : FontWeight.w400,
                color: liked ? AppTheme.green : AppTheme.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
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
