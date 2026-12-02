import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../auth/auth_repository.dart';
import 'post.dart';
import 'post_detail_page.dart';
import 'post_repository.dart';
import 'package:cooking/l10n/l10n.dart';

/// 마이페이지 '저장한 레시피'를 누르면 여는 즐겨찾기한 글 목록.
class SavedPostsPage extends StatefulWidget {
  const SavedPostsPage({
    super.key,
    required this.user,
    required this.repository,
  });
  final AppUser user;
  final PostRepository repository;
  @override
  State<SavedPostsPage> createState() => _SavedPostsPageState();
}

class _SavedPostsPageState extends State<SavedPostsPage> {
  late Future<List<CommunityPost>> _posts = widget.repository.bookmarked();

  Future<void> _open(CommunityPost post) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PostDetailPage(
          postId: post.id,
          user: widget.user,
          repository: widget.repository,
        ),
      ),
    );
    // 상세에서 즐겨찾기를 풀었을 수 있으니 다시 불러온다.
    if (mounted) setState(() => _posts = widget.repository.bookmarked());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr.savedPostsTitle)),
    body: FutureBuilder<List<CommunityPost>>(
      future: _posts,
      builder: (context, snapshot) {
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
                    onPressed: () =>
                        setState(() => _posts = widget.repository.bookmarked()),
                    child: Text(tr.commonReload),
                  ),
                ],
              ),
            ),
          );
        }
        final posts = snapshot.data!;
        if (posts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                tr.savedPostsEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.7, color: Color(0xFF718071)),
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          itemCount: posts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final post = posts[index];
            return Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: ValueKey('saved-${post.id}'),
                onTap: () => _open(post),
                leading: post.imageUrl == null
                    ? const Icon(Icons.bookmark_outline)
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          post.imageUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                title: Text(
                  post.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${post.authorName} · ${postDate(post.createdAt)}',
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
