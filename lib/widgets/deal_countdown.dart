import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Banner counting down to midnight, when the daily deals refresh.
class DealCountdownBanner extends StatefulWidget {
  const DealCountdownBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<DealCountdownBanner> createState() => _DealCountdownBannerState();
}

class _DealCountdownBannerState extends State<DealCountdownBanner> {
  Timer? _timer;
  Duration _left = _untilMidnight();

  static Duration _untilMidnight() {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1).difference(now);
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer _) {
      setState(() => _left = _untilMidnight());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final String clock = '${two(_left.inHours)}:'
        '${two(_left.inMinutes % 60)}:${two(_left.inSeconds % 60)}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        borderRadius: BorderRadius.circular(AppRadius.large),
        clipBehavior: Clip.antiAlias,
        color: Colors.transparent,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[AppColors.primary, AppColors.express],
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Flash Sale',
                          style: TextStyle(
                            color: AppColors.onStrong,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Text(
                          'Biggest discounts of the day',
                          style: TextStyle(color: AppColors.onStrong),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Ends in $clock',
                          style: const TextStyle(
                            color: AppColors.onStrong,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFeatures: <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.bolt, size: 56, color: AppColors.star),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
