import 'package:image_picker/image_picker.dart';

import '../../core/failures.dart';
import 'post.dart';
import 'package:cooking/l10n/l10n.dart';

/// 갤러리에서 글 사진 1장을 고른다. 고르지 않으면 null.
/// 긴 변을 1600px로 줄여 저장소 용량(5MB)을 넘지 않게 한다.
Future<PostImage?> pickPostImage() async {
  final photo = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
    requestFullMetadata: false,
  );
  if (photo == null) return null;
  final bytes = await photo.readAsBytes();
  final extension = PostImage.detectExtension(bytes);
  if (extension == null) throw AppFailure(tr.postImageUnsupported);
  if (bytes.length > PostImage.maxBytes) {
    throw AppFailure(tr.postImageTooLarge);
  }
  return PostImage(bytes, extension);
}
