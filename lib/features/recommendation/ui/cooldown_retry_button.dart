/// AI 1분 한도(429)에 걸렸을 때 쓰는 다시 시도 버튼 (도원 추가, 2026-12-02).
/// 40명이 동시에 실패해도 같은 순간에 다시 몰리지 않게, 사람마다 다른 시간(20~50초)을 센 뒤 눌린다.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cooking/l10n/l10n.dart';

/// 429 뒤 기다릴 시간(초). 20~50초 중 무작위.
int rateLimitWaitSeconds([Random? random]) => 20 + (random ?? Random()).nextInt(31);

class CooldownRetryButton extends StatefulWidget {
  const CooldownRetryButton({
    super.key,
    required this.seconds,
    required this.label,
    required this.onPressed,
  });

  /// 기다릴 시간(초). 0이면 바로 누를 수 있다.
  final int seconds;
  final String label;
  final VoidCallback onPressed;

  @override
  State<CooldownRetryButton> createState() => _CooldownRetryButtonState();
}

class _CooldownRetryButtonState extends State<CooldownRetryButton> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_left > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _left--);
        if (_left <= 0) timer.cancel();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _left > 0 ? null : widget.onPressed,
    icon: const Icon(Icons.refresh),
    label: Text(_left > 0 ? tr.recRetryIn(_left) : widget.label),
  );
}
