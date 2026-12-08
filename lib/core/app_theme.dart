import 'package:flutter/material.dart';

/// FreshPlate 디자인(용승, `모프-디자인` 브랜치의 모프 팀플.pdf, 2026-12-07 적용).
/// 초록 버튼, 연회색 바탕, 얇은 회색 테두리의 흰 카드, 모서리 6.
abstract final class AppTheme {
  static const green = Color(0xFF3F8159);
  static const greenSoft = Color(0xFFEDF4EF); // 고른 메뉴·탭 바탕
  static const background = Color(0xFFF6F6F6);
  static const ink = Color(0xFF222222);
  static const muted = Color(0xFF777777);
  static const line = Color(0xFFDDDDDD);
  static const danger = Color(0xFFB94A43);
  static const radius = 6.0;

  /// 이 너비부터 왼쪽 세로 메뉴와 2단 배치를 쓴다(태블릿 가로). 좁으면 아래 탭·1단.
  static const wideWidth = 840.0;
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideWidth;

  /// 2단(왼쪽·오른쪽 칸)은 기기 화면 폭이 아니라 그 화면이 실제로 받은 폭(LayoutBuilder)으로 정한다.
  /// 왼쪽 메뉴를 빼면 남는 폭이 좁은 태블릿(TB301FU 가로 853 → 662)에서 칸이 쪼개지던 것 (2026-12-08).
  /// 회전·분할 화면·다른 기기에서도 받은 폭에 맞춰 자동으로 1단/2단이 바뀐다.
  static bool twoColumns(BoxConstraints box) => box.maxWidth >= wideWidth;

  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: green,
      primary: green,
      surface: Colors.white,
      onSurface: ink,
      error: danger,
    ),
    scaffoldBackgroundColor: background,
    dividerColor: line,
    dividerTheme: const DividerThemeData(color: line, thickness: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Color(0xFF8A8A8A)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: const BorderSide(color: green, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: green,
        disabledBackgroundColor: const Color(0xFFEDEDED),
        disabledForegroundColor: const Color(0xFF888888),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: _shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: Colors.white,
        foregroundColor: ink,
        side: const BorderSide(color: line),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        shape: _shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: green, shape: _shape),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: const BorderSide(color: line),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
      side: const BorderSide(color: Color(0xFFBBBBBB)),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: greenSoft,
      side: const BorderSide(color: line),
      shape: _shape,
      labelStyle: const TextStyle(color: ink),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(_shape),
        side: const WidgetStatePropertyAll(BorderSide(color: line)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? greenSoft : Colors.white,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? green : muted,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: _shape,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: greenSoft,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF333333),
      shape: _shape,
    ),
  );
}

/// 앱 이름 글자 로고. 2026-12-07 FreshPlate → SolCook(솔쿡, 도원 결정).
class CookingBrand extends StatelessWidget {
  const CookingBrand({super.key, this.size = 22});
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    'SolCook',
    style: TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w700,
      color: AppTheme.green,
    ),
  );
}

/// 디자인의 화면 머리: 큰 제목, 회색 설명, 오른쪽 버튼, 아래 구분선.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
  });
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.chevron_left, size: 28),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.ink,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 13, color: AppTheme.muted),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
      const SizedBox(height: 16),
      const Divider(height: 1),
      const SizedBox(height: 24),
    ],
  );
}

/// 디자인의 흰 카드(얇은 회색 테두리) + 굵은 소제목.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 16),
          ],
          child,
        ],
      ),
    ),
  );
}

/// 넓은 화면이면 [left]·[right]를 나란히(비율 [leftFlex]:[rightFlex]), 좁으면 위아래로.
class WideSplit extends StatelessWidget {
  const WideSplit({
    super.key,
    required this.left,
    required this.right,
    this.leftFlex = 1,
    this.rightFlex = 1,
    this.gap = 24,
  });
  final Widget left, right;
  final int leftFlex, rightFlex;
  final double gap;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => c.maxWidth >= 720
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: leftFlex, child: left),
              SizedBox(width: gap),
              Expanded(flex: rightFlex, child: right),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              left,
              SizedBox(height: gap),
              right,
            ],
          ),
  );
}

class NoticeBox extends StatelessWidget {
  const NoticeBox(this.message, {super.key, this.error = false});
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: error ? const Color(0xFFFFF0EC) : const Color(0xFFEDF4E8),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: TextStyle(
          height: 1.6,
          color: error ? const Color(0xFF963E2D) : AppTheme.green,
        ),
      ),
    ),
  );
}

String postDate(DateTime time) {
  final date = time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}.${two(date.month)}.${two(date.day)} ${two(date.hour)}:${two(date.minute)}';
}
