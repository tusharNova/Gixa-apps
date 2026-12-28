import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

class RegistrationSuccessDialog extends StatefulWidget {
  final String firstName;
  final int airRank;
  final VoidCallback onContinue;

  const RegistrationSuccessDialog({
    Key? key,
    required this.firstName,
    required this.airRank,
    required this.onContinue,
  }) : super(key: key);

  @override
  State<RegistrationSuccessDialog> createState() =>
      _RegistrationSuccessDialogState();
}

class _RegistrationSuccessDialogState extends State<RegistrationSuccessDialog> {
  Timer? _autoCloseTimer;
  bool _hasContinued = false;

  @override
  void initState() {
    super.initState();
    _autoCloseTimer = Timer(const Duration(seconds: 3), _handleContinue);
  }

  void _handleContinue() {
    if (!mounted || _hasContinued) return;
    _hasContinued = true;
    _autoCloseTimer?.cancel();
    widget.onContinue();
  }

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _handleContinue();
        return false;
      },
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: _handleContinue,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/images/congrats_genie.png',
                  width: MediaQuery.of(context).size.width * 0.90,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
