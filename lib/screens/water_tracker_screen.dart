
import 'dart:ui';

import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class WaterTrackerScreen extends StatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  State<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends State<WaterTrackerScreen> {
  int _glasses = 0;
  bool _isLoading = true;
  bool _isSaving = false;

  static const int _dailyGoal = 8;

  static const Color coral = Color(0xFFFF9A86);
  static const Color peach = Color(0xFFFFB399);
  static const Color orange = Color(0xFFFFD6A6);
  static const Color cream = Color(0xFFFFF0BE);

  @override
  void initState() {
    super.initState();
    _loadWaterIntake();
  }

  Future<void> _loadWaterIntake() async {
    try {
      final glasses = await AuthService.getWaterIntake();

      if (!mounted) return;

      setState(() {
        _glasses = glasses.clamp(0, _dailyGoal);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load water intake: $e');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load water intake')),
      );
    }
  }

  Future<void> _saveWaterIntake(int amount) async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await AuthService.updateWaterIntake(amount);
    } catch (e) {
      debugPrint('Failed to save water intake: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save water intake')),
      );

      await _loadWaterIntake();
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _updateWater(int amount) {
    if (_isLoading || _isSaving) return;

    final newAmount = amount.clamp(0, _dailyGoal);

    if (newAmount == _glasses) return;

    setState(() {
      _glasses = newAmount;
    });

    _saveWaterIntake(newAmount);
  }

  void _addWater() {
    _updateWater(_glasses + 1);
  }

  void _removeWater() {
    _updateWater(_glasses - 1);
  }

  void _setWaterAmount(int amount) {
    _updateWater(amount);
  }

  @override
  Widget build(BuildContext context) {
    final double progress = _glasses / _dailyGoal;
    final bool goalCompleted = _glasses == _dailyGoal;

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildIntro(),
                    const SizedBox(height: 22),
                    _buildProgressCard(
                      progress: progress,
                      goalCompleted: goalCompleted,
                    ),
                    const SizedBox(height: 20),
                    _buildGlassSelector(),
                    const SizedBox(height: 20),
                    _buildControls(),
                    const SizedBox(height: 20),
                    _buildHydrationTip(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        _buildGlassButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Water Intake',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342C32),
            ),
          ),
        ),
        _buildGlassButton(icon: Icons.water_drop_rounded, onTap: () {}),
      ],
    );
  }

  Widget _buildIntro() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stay Hydrated',
          style: TextStyle(
            fontSize: 31,
            fontWeight: FontWeight.w800,
            color: Color(0xFF342C32),
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Keep your body refreshed and energized throughout the day.',
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: Color(0xFF71666A),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard({
    required double progress,
    required bool goalCompleted,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.72),
                Colors.white.withValues(alpha: 0.38),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: coral.withValues(alpha: 0.16),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 190,
                    width: 190,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedProgress, child) {
                        return CircularProgressIndicator(
                          value: animatedProgress,
                          strokeWidth: 14,
                          backgroundColor: orange.withValues(alpha: 0.45),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(coral),
                          strokeCap: StrokeCap.round,
                        );
                      },
                    ),
                  ),
                  Container(
                    height: 145,
                    width: 145,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          peach.withValues(alpha: 0.55),
                          orange.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          goalCompleted
                              ? Icons.check_circle_rounded
                              : Icons.water_drop_rounded,
                          size: 34,
                          color: coral,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$_glasses',
                          style: const TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF342C32),
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'of 8 glasses',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF71666A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  goalCompleted
                      ? 'Daily hydration goal completed!'
                      : '${_dailyGoal - _glasses} more glasses to reach your goal',
                  key: ValueKey(
                    goalCompleted ? 'completed' : _dailyGoal - _glasses,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: goalCompleted ? coral : const Color(0xFF55494E),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassSelector() {
    return _buildGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s Progress',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342C32),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap a glass to quickly update your intake.',
            style: TextStyle(fontSize: 13, color: Color(0xFF71666A)),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(_dailyGoal, (index) {
              final int glassNumber = index + 1;
              final bool filled = glassNumber <= _glasses;

              return GestureDetector(
                onTap: () => _setWaterAmount(glassNumber),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: filled
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [coral, peach],
                          )
                        : null,
                    color: filled ? null : Colors.white.withValues(alpha: 0.55),
                    border: Border.all(
                      color: filled
                          ? Colors.transparent
                          : Colors.white.withValues(alpha: 0.8),
                    ),
                    boxShadow: filled
                        ? [
                            BoxShadow(
                              color: coral.withValues(alpha: 0.18),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    filled
                        ? Icons.water_drop_rounded
                        : Icons.water_drop_outlined,
                    color: filled ? Colors.white : const Color(0xFFB9A9A9),
                    size: 23,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon: Icons.remove_rounded,
            label: 'Remove',
            onTap: _removeWater,
            isPrimary: false,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _buildActionButton(
            icon: Icons.add_rounded,
            label: 'Add Water',
            onTap: _addWater,
            isPrimary: true,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: isPrimary
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [coral, peach],
                  )
                : null,
            color: isPrimary ? null : Colors.white.withValues(alpha: 0.55),
            border: Border.all(
              color: isPrimary
                  ? Colors.transparent
                  : Colors.white.withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: isPrimary
                    ? coral.withValues(alpha: 0.20)
                    : Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isPrimary ? Colors.white : const Color(0xFF55494E),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: isPrimary ? Colors.white : const Color(0xFF55494E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHydrationTip() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                peach.withValues(alpha: 0.42),
                orange.withValues(alpha: 0.35),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lightbulb_rounded, color: coral),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hydration Tip',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF342C32),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Keep sipping water regularly instead of drinking it all at once.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Color(0xFF71666A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: Colors.white.withValues(alpha: 0.45),
            border: Border.all(color: Colors.white.withValues(alpha: 0.75)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Ink(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            color: Colors.white.withValues(alpha: 0.52),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF55494E)),
        ),
      ),
    );
  }
}
