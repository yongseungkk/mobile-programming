import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../../core/text_limits.dart';
import '../../core/validators.dart';
import 'post.dart';
import 'post_photo.dart';
import 'post_repository.dart';
import 'package:cooking/l10n/l10n.dart';

class PostEditorPage extends StatefulWidget {
  const PostEditorPage({
    super.key,
    required this.repository,
    this.post,
    this.initialTitle,
    this.initialBody,
  });
  final PostRepository repository;
  final CommunityPost? post;

  /// 새 글을 미리 채울 제목·본문 (만든 요리 공유, 도원 추가 2026-12-03). [post]가 있으면 쓰지 않는다.
  final String? initialTitle;
  final String? initialBody;
  @override
  State<PostEditorPage> createState() => _PostEditorPageState();
}

class _PostEditorPageState extends State<PostEditorPage> {
  final _form = GlobalKey<FormState>();
  final _requestId = const Uuid().v4();
  late final TextEditingController _title;
  late final TextEditingController _body;
  bool _busy = false;
  bool _allowPop = false;
  bool _prompting = false;
  String? _error;

  // 사진 1장: 새로 고른 사진, 또는 기존 사진 빼기
  PostImage? _newImage;
  bool _removeImage = false;
  bool _pickingPhoto = false;
  bool get _imageChanged => _newImage != null || _removeImage;
  String? get _existingImageUrl => _removeImage ? null : widget.post?.imageUrl;
  bool get _hasExistingImage => !_removeImage && widget.post?.imagePath != null;

  bool get _dirty =>
      _imageChanged ||
      _title.text != (widget.post?.title ?? widget.initialTitle ?? '') ||
      _body.text != (widget.post?.body ?? widget.initialBody ?? '');

  Future<void> _pickPhoto() async {
    if (_busy || _pickingPhoto) return;
    setState(() {
      _pickingPhoto = true;
      _error = null;
    });
    try {
      final image = await pickPostImage();
      if (image != null && mounted) setState(() => _newImage = image);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AppFailure
              ? error.message
              : tr.editorPhotoError,
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _dropPhoto() => setState(() {
    _newImage = null;
    _removeImage = widget.post?.imagePath != null;
  });

  Widget _photoSection() {
    final preview = _newImage != null
        ? Image.memory(Uint8List.fromList(_newImage!.bytes), fit: BoxFit.cover)
        : _existingImageUrl != null
        ? Image.network(
            _existingImageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
          )
        : null;
    final hasPhoto = _newImage != null || _hasExistingImage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (preview != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Semantics(label: tr.postPhoto, child: preview),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('post-pick-photo'),
              onPressed: _busy || _pickingPhoto ? null : _pickPhoto,
              icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(hasPhoto ? tr.editorChangePhoto : tr.editorAddPhoto),
            ),
            if (hasPhoto)
              TextButton.icon(
                key: const Key('post-remove-photo'),
                onPressed: _busy || _pickingPhoto ? null : _dropPhoto,
                icon: const Icon(Icons.close, size: 18),
                label: Text(tr.editorRemovePhoto),
              ),
          ],
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(
      text: widget.post?.title ?? widget.initialTitle,
    );
    _body = TextEditingController(
      text: widget.post?.body ?? widget.initialBody,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _exit([CommunityPost? result]) {
    setState(() {
      _allowPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  Future<void> _close() async {
    if (_busy || _prompting) return;
    if (!_dirty) {
      _exit();
      return;
    }
    _prompting = true;
    final discard = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(tr.editorDiscardTitle),
        content: Text(tr.editorDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.editorKeepWriting),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.editorLeave),
          ),
        ],
      ),
    );
    _prompting = false;
    if (discard == true && mounted) _exit();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = widget.post == null
          ? await widget.repository.create(
              requestId: _requestId,
              title: _title.text,
              body: _body.text,
              image: _newImage,
            )
          : await widget.repository.update(
              widget.post!.id,
              title: _title.text,
              body: _body.text,
              image: _newImage,
              removeImage: _removeImage && _newImage == null,
            );
      if (mounted) _exit(saved);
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
  Widget build(BuildContext context) => PopScope<CommunityPost>(
    canPop: _allowPop || (!_dirty && !_busy),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _busy ? null : _close,
          tooltip: tr.commonBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          widget.post == null ? tr.communityWrite : tr.editorEditTitle,
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    tr.editorHeading,
                    style: TextStyle(
                      fontSize: 21,
                      height: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr.editorSubheading,
                    style: TextStyle(color: Color(0xFF718071), height: 1.7),
                  ),
                  const SizedBox(height: 28),
                  _photoSection(),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const Key('post-title'),
                    controller: _title,
                    enabled: !_busy,
                    validator: Validators.title,
                    // 글자 수는 서버와 같은 방식으로 센다 (이모지 포함)
                    inputFormatters: [RuneLimitFormatter(80)],
                    buildCounter: runeCounter(_title, 80),
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      errorMaxLines: 3,
                      labelText: tr.fieldTitle,
                      hintText: tr.editorTitleHint,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('post-body'),
                    controller: _body,
                    enabled: !_busy,
                    validator: Validators.body,
                    inputFormatters: [RuneLimitFormatter(5000)],
                    buildCounter: runeCounter(_body, 5000),
                    minLines: 8,
                    maxLines: 20,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      errorMaxLines: 3,
                      labelText: tr.fieldBody,
                      alignLabelWithHint: true,
                      hintText: tr.editorBodyHint,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    NoticeBox(_error!, error: true),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('save-post'),
                    onPressed: _busy ? null : _save,
                    child: Text(
                      _busy
                          ? tr.editorSaving
                          : widget.post == null
                          ? tr.editorPublish
                          : tr.editorSaveEdit,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
