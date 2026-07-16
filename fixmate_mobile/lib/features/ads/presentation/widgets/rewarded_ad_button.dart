import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../data/services/admob_service.dart';

class RewardedAdButton extends StatefulWidget {
  const RewardedAdButton({super.key, required this.label});

  final String label;

  @override
  State<RewardedAdButton> createState() => _RewardedAdButtonState();
}

class _RewardedAdButtonState extends State<RewardedAdButton> {
  RewardedAd? _ad;
  bool _loading = false;

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      label: widget.label,
      icon: Icons.play_circle_outline,
      isLoading: _loading,
      variant: CustomButtonVariant.outline,
      onPressed: _loading ? null : _loadAndShow,
    );
  }

  void _loadAndShow() {
    setState(() => _loading = true);
    AdMobService.loadRewardedAd(
      onLoaded: (ad) {
        _ad = ad;
        setState(() => _loading = false);
        ad.show(onUserEarnedReward: (_, __) {});
      },
      onFailed: (_) {
        if (!mounted) return;
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rewarded ad is not ready yet.')),
        );
      },
    );
  }
}
