import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'my_page_data.dart';
import 'my_page_widgets.dart';
import 'profile_photo.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:cooking/core/text_limits.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    required this.initial,
    required this.onSave,
    this.recoveredPhoto,
  });

  final UserProfile initial;
  final Future<void> Function(UserProfile) onSave;
  final Future<Uint8List?>? recoveredPhoto;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nickname;
  late final TextEditingController _bio;
  Uint8List? _photoBytes;
  bool _pickingPhoto = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nickname = TextEditingController(text: widget.initial.nickname);
    _bio = TextEditingController(text: widget.initial.bio);
    _photoBytes = widget.initial.photoBytes;
    final recovered = widget.recoveredPhoto;
    if (recovered != null) unawaited(_selectPhoto(() => recovered));
  }

  @override
  void dispose() {
    _nickname.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _selectPhoto(Future<Uint8List?> Function() select) async {
    setState(() {
      _pickingPhoto = true;
      _error = null;
    });
    try {
      final photo = await select();
      if (photo != null && mounted) setState(() => _photoBytes = photo);
    } catch (_) {
      if (mounted) {
        setState(() => _error = tr.profilePhotoError);
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (_saving || _pickingPhoto || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        UserProfile(
          nickname: _nickname.text.trim(),
          bio: _bio.text.trim(),
          photoBytes: _photoBytes,
        ),
      );
      if (mounted) Navigator.of(context).pop(tr.profileSaved);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = tr.profileSaveError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _pickingPhoto || _saving;
    return MyPageEditor(
      title: tr.profileEdit,
      saveLabel: tr.profileSave,
      saving: _saving,
      error: _error,
      onSave: _pickingPhoto ? null : _save,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MyPagePanel(
              child: Column(
                children: [
                  MyPageAvatar(photoBytes: _photoBytes, size: 94),
                  const SizedBox(height: 15),
                  MyPageSectionTitle(tr.profilePhoto),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(
                          _pickingPhoto
                              ? tr.commonLoading
                              : tr.profilePickPhoto,
                        ),
                        onPressed: busy
                            ? null
                            : () => _selectPhoto(pickProfilePhoto),
                      ),
                      if (_photoBytes != null)
                        TextButton(
                          onPressed: busy
                              ? null
                              : () => setState(() {
                                  _photoBytes = null;
                                  _error = null;
                                }),
                          child: Text(tr.profileRemovePhoto),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            MyPagePanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nickname,
                    enabled: !_saving,
                    // (도원 연결) 계정 이름과 같은 방식으로 16자를 센다 (이모지 포함)
                    inputFormatters: [RuneLimitFormatter(16)],
                    buildCounter: runeCounter(_nickname, 16),
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: tr.fieldNickname),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? tr.validateRequired(tr.fieldNickname)
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bio,
                    enabled: !_saving,
                    maxLength: 60,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: tr.profileBio),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
