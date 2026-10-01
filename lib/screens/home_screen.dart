import 'dart:convert';
import 'dart:ui';
import 'ai_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'water_tracker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // App palette
  static const Color coral = Color(0xFFFF9A86);
  static const Color peach = Color(0xFFFFB399);
  static const Color orange = Color(0xFFFFD6A6);
  static const Color cream = Color(0xFFFFF0BE);

  int _waterGlasses = 0;
  bool _workoutCompletedToday = false;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    final prefs = await SharedPreferences.getInstance();

    final today = DateTime.now();

    final todayString = '${today.year}-${today.month}-${today.day}';

    final savedWaterDate = prefs.getString('water_date');

    int waterGlasses = 0;

    if (savedWaterDate == todayString) {
      waterGlasses = prefs.getInt('water_glasses') ?? 0;
    }

    final savedWorkouts = prefs.getStringList('workout_history') ?? [];

    bool workoutCompleted = false;

    for (final workout in savedWorkouts) {
      final data = Map<String, dynamic>.from(jsonDecode(workout));

      final dateString = data['date']?.toString();

      if (dateString == null) {
        continue;
      }

      final workoutDate = DateTime.tryParse(dateString);

      if (workoutDate == null) {
        continue;
      }

      if (workoutDate.year == today.year &&
          workoutDate.month == today.month &&
          workoutDate.day == today.day) {
        workoutCompleted = true;
        break;
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _waterGlasses = waterGlasses;
      _workoutCompletedToday = workoutCompleted;
    });
  }

  Future<void> _openWaterTracker() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WaterTrackerScreen()),
    );

    _loadHomeData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader()
                  .animate()
                  .fadeIn(duration: 500.ms)
                  .slideY(
                    begin: -0.08,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 24),

              _buildActivityCard()
                  .animate(delay: 100.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 18),

              _buildStatsRow()
                  .animate(delay: 180.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 26),

              _buildSectionTitle('Recent Workout', 'View all')
                  .animate(delay: 260.ms)
                  .fadeIn(duration: 450.ms)
                  .slideX(
                    begin: 0.08,
                    end: 0,
                    duration: 450.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 12),

              _buildWorkoutCard()
                  .animate(delay: 320.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 20),

              _buildDailyGoalsCard()
                  .animate(delay: 400.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(
                    begin: 0.12,
                    end: 0,
                    duration: 500.ms,
                    curve: Curves.easeOutCubic,
                  ),

              const SizedBox(height: 18),

              _buildFitAiButton()
                  .animate(delay: 480.ms)
                  .fadeIn(duration: 550.ms)
                  .scale(
                    begin: const Offset(0.94, 0.94),
                    end: const Offset(1, 1),
                    duration: 550.ms,
                    curve: Curves.easeOutBack,
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good Morning!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.brown.shade900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Let\'s stay active today',
                style: TextStyle(fontSize: 15, color: Colors.brown.shade600),
              ),
            ],
          ),
        ),

        _buildGlassIconButton(
          icon: Icons.notifications_none_rounded,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildActivityCard() {
    return _GlassCard(
      borderRadius: 28,
      padding: const EdgeInsets.all(24),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [coral, peach, orange],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.directions_run_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              const Text(
                'Today\'s Activity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          const Text(
            '6,420',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),

          const Text(
            'steps',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),

          const SizedBox(height: 22),

          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 0.64),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 11,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Goal',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '64%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child:
              _buildStatCard(
                    icon: Icons.local_fire_department_rounded,
                    title: 'Calories',
                    value: '420',
                    unit: 'kcal',
                    iconColor: coral,
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.92, 0.92),
                    end: const Offset(1, 1),
                    duration: 500.ms,
                    curve: Curves.easeOutBack,
                  )
                  .shimmer(delay: 700.ms, duration: 1200.ms),
        ),

        const SizedBox(width: 14),

        Expanded(
          child:
              _buildStatCard(
                icon: Icons.water_drop_rounded,
                title: 'Water',
                value: '$_waterGlasses/8',
                unit: 'glasses',
                iconColor: Colors.blueAccent,
                onTap: _openWaterTracker,
              ).animate().scale(
                begin: const Offset(0.92, 0.92),
                end: const Offset(1, 1),
                duration: 600.ms,
                curve: Curves.easeOutBack,
              ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required Color iconColor,
    VoidCallback? onTap,
  }) {
    return _GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),

          const SizedBox(height: 14),

          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.brown.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 4),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: Colors.brown.shade900,
                ),
              ),

              const SizedBox(width: 4),

              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  unit,
                  style: TextStyle(fontSize: 11, color: Colors.brown.shade500),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: Colors.brown.shade900,
          ),
        ),

        TextButton(
          onPressed: () {},
          child: Text(
            action,
            style: const TextStyle(color: coral, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutCard() {
    return _GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(17),
      onTap: () {
        // Workout card interaction
      },
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [coral, peach]),
              borderRadius: BorderRadius.circular(18),
            ),
            child:
                const Icon(
                      Icons.directions_run_rounded,
                      color: Colors.white,
                      size: 27,
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .moveX(
                      begin: -2,
                      end: 2,
                      duration: 500.ms,
                      curve: Curves.easeInOut,
                    )
                    .then()
                    .moveX(
                      begin: 2,
                      end: -2,
                      duration: 500.ms,
                      curve: Curves.easeInOut,
                    ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Running',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.brown.shade900,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '30 minutes',
                  style: TextStyle(fontSize: 13, color: Colors.brown.shade500),
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: orange.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '280 kcal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.brown.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoalsCard() {
    final waterCompleted = _waterGlasses >= 8;

    final completedGoals =
        (waterCompleted ? 1 : 0) + (_workoutCompletedToday ? 1 : 0);

    final progress = completedGoals / 2;

    return _GlassCard(
      borderRadius: 26,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Today\'s Goals',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.brown.shade900,
                ),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: coral.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completedGoals/2',
                  style: const TextStyle(
                    color: coral,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildGoalRow(
            icon: Icons.water_drop_rounded,
            title: 'Water',
            value: '$_waterGlasses / 8 glasses',
            completed: waterCompleted,
          ),

          const SizedBox(height: 14),

          _buildGoalRow(
            icon: Icons.fitness_center_rounded,
            title: 'Workout',
            value: _workoutCompletedToday ? 'Completed' : 'Not completed',
            completed: _workoutCompletedToday,
          ),

          const SizedBox(height: 20),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 700),
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 9,
                  backgroundColor: Colors.brown.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(coral),
                );
              },
            ),
          ),

          const SizedBox(height: 9),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Progress',
                style: TextStyle(fontSize: 12, color: Colors.brown.shade500),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoalRow({
    required IconData icon,
    required String title,
    required String value,
    required bool completed,
  }) {
    return Row(
      children: [
        Container(
          height: 43,
          width: 43,
          decoration: BoxDecoration(
            color: completed
                ? coral.withValues(alpha: 0.18)
                : orange.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: completed ? coral : Colors.brown.shade500,
            size: 21,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.brown.shade800,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                style: TextStyle(fontSize: 12, color: Colors.brown.shade500),
              ),
            ],
          ),
        ),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Icon(
            completed
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            key: ValueKey(completed),
            color: completed ? coral : Colors.brown.withValues(alpha: 0.25),
            size: 24,
          ),
        ),
      ],
    );
  }

  Widget _buildFitAiButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AiChatScreen()),
          );
        },
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFF9A86), Color(0xFFFFB399), Color(0xFFFFD6A6)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.75),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withValues(alpha: 0.10),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFFFF7F6A),
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ask FitAI',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.brown.shade900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Your personal fitness assistant',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.brown.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.brown.shade700,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          ),
          child: Icon(icon, color: Colors.brown.shade700, size: 23),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final Gradient? gradient;
  final VoidCallback? onTap;

  const _GlassCard({
    required this.child,
    required this.padding,
    required this.borderRadius,
    this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient:
                gradient ??
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.72),
                    Colors.white.withValues(alpha: 0.42),
                  ],
                ),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) {
      return card;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      ),
    );
  }
}
