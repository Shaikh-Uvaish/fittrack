import 'dart:ui';
import '../services/auth_service.dart';
import 'package:flutter/material.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<Map<String, dynamic>> _workouts = [];

  int _totalCalories = 0;
  int _totalMinutes = 0;

  int _currentStreak = 0;
  int _bestStreak = 0;

  static const Color coral = Color(0xFFFF9A86);
  static const Color peach = Color(0xFFFFB399);
  static const Color orange = Color(0xFFFFD6A6);
  static const Color cream = Color(0xFFFFF0BE);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadWorkoutHistory();
    await _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final response = await AuthService.getProgress();

      if (!mounted) return;

      setState(() {
        _totalCalories = (response['totalCalories'] as num?)?.toInt() ?? 0;
        _totalMinutes = (response['totalDuration'] as num?)?.toInt() ?? 0;
        _currentStreak = (response['currentStreak'] as num?)?.toInt() ?? 0;
      });
    } catch (e) {
      debugPrint('Failed to load progress: $e');
    }
  }

  Future<void> _loadWorkoutHistory() async {
    try {
      final workouts = await AuthService.getWorkouts();

      if (!mounted) return;

      setState(() {
        _workouts = workouts.map((workout) {
          return {
            'name': workout['workoutName'] ?? 'Workout',
            'duration': '${workout['duration'] ?? 0} min',
            'calories': workout['calories'] ?? 0,
            'date': workout['date'],
          };
        }).toList();

        _calculateStreak();
      });
    } catch (e) {
      debugPrint('Failed to load workout history: $e');
    }
  }

  String _formatWorkoutTime() {
    final hours = _totalMinutes ~/ 60;
    final minutes = _totalMinutes % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '${minutes}m';
  }

  int _calculateGoalPercentage() {
    const weeklyGoal = 5;

    final completedWorkouts = _getWeeklyData()
        .where((activity) => activity > 0)
        .length;

    return ((completedWorkouts / weeklyGoal) * 100).round().clamp(0, 100);
  }

  void _calculateStreak() {
    final workoutDates = <DateTime>{};

    for (final workout in _workouts) {
      final dateString = workout['date']?.toString();

      if (dateString == null) {
        continue;
      }

      final date = DateTime.tryParse(dateString);

      if (date == null) {
        continue;
      }

      workoutDates.add(DateTime(date.year, date.month, date.day));
    }

    if (workoutDates.isEmpty) {
      _currentStreak = 0;
      _bestStreak = 0;
      return;
    }

    final sortedDates = workoutDates.toList()..sort();

    int bestStreak = 1;
    int sequence = 1;

    for (int i = 1; i < sortedDates.length; i++) {
      final difference = sortedDates[i].difference(sortedDates[i - 1]).inDays;

      if (difference == 1) {
        sequence++;

        if (sequence > bestStreak) {
          bestStreak = sequence;
        }
      } else {
        sequence = 1;
      }
    }

    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final yesterday = today.subtract(const Duration(days: 1));

    DateTime checkDate;

    if (workoutDates.contains(today)) {
      checkDate = today;
    } else if (workoutDates.contains(yesterday)) {
      checkDate = yesterday;
    } else {
      _currentStreak = 0;
      _bestStreak = bestStreak;
      return;
    }

    int currentStreak = 0;

    while (workoutDates.contains(checkDate)) {
      currentStreak++;

      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    _currentStreak = currentStreak;
    _bestStreak = bestStreak;
  }

  @override
  Widget build(BuildContext context) {
    final goalPercentage = _calculateGoalPercentage();

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: coral,
          backgroundColor: Colors.white,
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),

                const SizedBox(height: 24),

                _buildWelcomeSection(),

                const SizedBox(height: 22),

                _buildWeeklyChart(),

                const SizedBox(height: 22),

                _buildSectionTitle('This Week'),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.directions_walk_rounded,
                        title: 'Steps',
                        value: 'Coming Soon',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.local_fire_department_rounded,
                        title: 'Calories',
                        value: '$_totalCalories',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.timer_rounded,
                        title: 'Workout',
                        value: _formatWorkoutTime(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.emoji_events_rounded,
                        title: 'Goal',
                        value: '$goalPercentage%',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                _buildGoalCard(goalPercentage),

                const SizedBox(height: 18),

                _buildStreakCard(),

                if (_workouts.isNotEmpty) ...[
                  const SizedBox(height: 26),

                  _buildSectionTitle('Recent Workouts'),

                  const SizedBox(height: 14),

                  ..._workouts.reversed
                      .take(5)
                      .map((workout) => _buildWorkoutItem(workout)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Progress',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: Color(0xFF342C32),
            ),
          ),
        ),
        _buildGlassButton(icon: Icons.refresh_rounded, onTap: _loadData),
      ],
    );
  }

  Widget _buildWelcomeSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Weekly Progress',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Color(0xFF342C32),
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Keep moving, stay consistent, and watch your progress grow.',
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: Color(0xFF71666A),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart() {
    final weeklyData = _getWeeklyData();

    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: 300,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.72),
                Colors.white.withValues(alpha: 0.38),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: coral.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(colors: [coral, peach]),
                    ),
                    child: const Icon(
                      Icons.bar_chart_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Activity',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF342C32),
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Last 7 days',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8A7D82),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(weeklyData.length, (index) {
                    final hasActivity = weeklyData[index] > 0;

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: weeklyData[index]),
                              duration: Duration(
                                milliseconds: 450 + (index * 80),
                              ),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return FractionallySizedBox(
                                  heightFactor: value == 0 ? 0.025 : value,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 24,
                                    decoration: BoxDecoration(
                                      gradient: hasActivity
                                          ? const LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [coral, peach],
                                            )
                                          : null,
                                      color: hasActivity
                                          ? null
                                          : orange.withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          days[index],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: hasActivity
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: hasActivity
                                ? const Color(0xFF55494E)
                                : const Color(0xFF9A8E92),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<double> _getWeeklyData() {
    final data = List<double>.filled(7, 0);

    final today = DateTime.now();

    for (final workout in _workouts) {
      final dateString = workout['date']?.toString();

      if (dateString == null) {
        continue;
      }

      final workoutDate = DateTime.tryParse(dateString);

      if (workoutDate == null) {
        continue;
      }

      final difference = DateTime(today.year, today.month, today.day)
          .difference(
            DateTime(workoutDate.year, workoutDate.month, workoutDate.day),
          )
          .inDays;

      if (difference >= 0 && difference < 7) {
        final index = 6 - difference;
        data[index] = 1.0;
      }
    }

    return data;
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Color(0xFF342C32),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          height: 135,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            color: Colors.white.withValues(alpha: 0.48),
            border: Border.all(color: Colors.white.withValues(alpha: 0.78)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(colors: [peach, orange]),
                ),
                child: Icon(icon, color: const Color(0xFF6A4B45), size: 22),
              ),

              const Spacer(),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF817479),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF342C32),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(int percentage) {
    final double progress = percentage / 100;

    return _buildGlassContainer(
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [coral, peach]),
                ),
                child: const Icon(
                  Icons.track_changes_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Goal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF342C32),
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      '5 workouts per week',
                      style: TextStyle(fontSize: 12, color: Color(0xFF817479)),
                    ),
                  ],
                ),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF342C32),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 11,
                  backgroundColor: orange.withValues(alpha: 0.4),
                  valueColor: const AlwaysStoppedAnimation<Color>(coral),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [coral, peach, orange],
            ),
            boxShadow: [
              BoxShadow(
                color: coral.withValues(alpha: 0.22),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    height: 55,
                    width: 55,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.32),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_fire_department_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 14),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Streak',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Consistency is the key to progress.',
                          style: TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      Text(
                        '$_currentStreak',
                        style: const TextStyle(
                          fontSize: 31,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _currentStreak == 1 ? 'day' : 'days',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Container(height: 1, color: Colors.white.withValues(alpha: 0.35)),

              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _currentStreak == 0
                        ? 'Complete a workout to start!'
                        : 'Keep the streak going!',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Best: $_bestStreak '
                    '${_bestStreak == 1 ? 'day' : 'days'}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutItem(Map<String, dynamic> workout) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: _buildGlassContainer(
        radius: 21,
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [coral, peach]),
              ),
              child: const Icon(
                Icons.fitness_center_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout['name']?.toString() ?? 'Workout',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF342C32),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${workout['duration']} • '
                    '${workout['calories']} kcal',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF817479),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, color: coral, size: 19),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassContainer({
    required Widget child,
    double radius = 24,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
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
          ),
          child: Icon(icon, size: 21, color: const Color(0xFF55494E)),
        ),
      ),
    );
  }
}
