import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'package:cooking/l10n/l10n.dart';

/// 2026-12-07 FreshPlate 디자인 색으로 맞춤(예전 주황·베이지 → 초록·회색).
class MyPageColors {
  static const background = AppTheme.background;
  static const card = Colors.white;
  static const line = AppTheme.line;
  static const ink = AppTheme.ink;
  static const muted = AppTheme.muted;
  static const accent = AppTheme.green;
  static const peach = AppTheme.greenSoft;
}

class MyPageAvatar extends StatelessWidget {
  const MyPageAvatar({super.key, required this.photoBytes, required this.size});

  final Uint8List? photoBytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = photoBytes;
    final placeholder = Icon(
      Icons.person_rounded,
      size: size * .55,
      color: MyPageColors.muted,
    );
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: MyPageColors.peach,
          child: ExcludeSemantics(
            child: photo == null
                ? placeholder
                : Image.memory(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => placeholder,
                  ),
          ),
        ),
      ),
    );
  }
}

class MyPagePanel extends StatelessWidget {
  const MyPagePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MyPageColors.card,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: MyPageColors.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class MyPageSectionTitle extends StatelessWidget {
  const MyPageSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: MyPageColors.ink,
          letterSpacing: -.35,
        ),
      ),
    );
  }
}

class MyPageEditor extends StatelessWidget {
  const MyPageEditor({
    super.key,
    required this.title,
    required this.body,
    required this.saveLabel,
    required this.saving,
    required this.onSave,
    this.error,
    this.canLeave = true,
  });

  final String title;
  final Widget body;
  final String saveLabel;
  final bool saving;
  final VoidCallback? onSave;
  final String? error;

  /// false면 뒤로 버튼을 숨기고 뒤로가기를 막는다. 저장해야만 닫힌다
  /// (첫 로그인 필수 설문, 2026-12-02).
  final bool canLeave;

  // FreshPlate 디자인(2026-12-07): 뒤로 + 제목 머리, 내용, 아래 오른쪽 [저장](좁으면 꽉 차게).
  @override
  Widget build(BuildContext context) {
    final wide = AppTheme.isWide(context);
    return PopScope(
      canPop: canLeave && !saving,
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide ? double.infinity : 540,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        wide ? 36 : 16,
                        wide ? 28 : 12,
                        wide ? 36 : 16,
                        22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PageHeader(
                            title: title,
                            onBack: canLeave && !saving
                                ? () => Navigator.of(context).maybePop()
                                : null,
                          ),
                          body,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 36 : 16,
                      8,
                      wide ? 36 : 16,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: wide
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.stretch,
                      children: [
                        if (error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                error!,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          ),
                        SizedBox(
                          width: wide ? 236 : null,
                          child: FilledButton(
                            onPressed: saving ? null : onSave,
                            child: Text(saving ? tr.commonSaving : saveLabel),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
