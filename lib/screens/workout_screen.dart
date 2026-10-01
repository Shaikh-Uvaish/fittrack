import 'dart:ui';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'workout_detail_screen.dart';
import 'workout_history_screen.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  static const Color coral = Color(0xFFFF9A86);
  static const Color peach = Color(0xFFFFB399);
  static const Color orange = Color(0xFFFFD6A6);
  static const Color cream = Color(0xFFFFF0BE);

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
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Workout',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.brown.shade900,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Move your body, feel your best.',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.brown.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _buildGlassIconButton(
                    icon: Icons.history_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const WorkoutHistoryScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Section title
              Text(
                'Choose Your Workout',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.brown.shade900,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Select an activity and start moving.',
                style: TextStyle(fontSize: 14, color: Colors.brown.shade600),
              ),

              const SizedBox(height: 20),

              // Workout grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.95,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  WorkoutCard(
                        icon: Icons.directions_run_rounded,
                        title: 'Running',
                        duration: '15 min',
                        calories: 280,
                        gradient: const LinearGradient(colors: [coral, peach]),
                        onTap: () {
                          _openWorkout(
                            context,
                            'Running',
                            Icons.directions_run_rounded,
                            '15 min',
                            280,
                          );
                        },
                      )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ),

                  WorkoutCard(
                        icon: Icons.fitness_center_rounded,
                        title: 'Strength',
                        duration: '45 min',
                        calories: 350,
                        gradient: const LinearGradient(colors: [peach, orange]),
                        onTap: () {
                          _openWorkout(
                            context,
                            'Strength',
                            Icons.fitness_center_rounded,
                            '45 min',
                            350,
                          );
                        },
                      )
                      .animate()
                      .fadeIn(delay: 120.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ),

                  WorkoutCard(
                        icon: Icons.directions_bike_rounded,
                        title: 'Cycling',
                        duration: '20 min',
                        calories: 300,
                        gradient: const LinearGradient(colors: [orange, cream]),
                        onTap: () {
                          _openWorkout(
                            context,
                            'Cycling',
                            Icons.directions_bike_rounded,
                            '20 min',
                            300,
                          );
                        },
                      )
                      .animate()
                      .fadeIn(delay: 240.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ),

                  WorkoutCard(
                        icon: Icons.self_improvement_rounded,
                        title: 'Yoga',
                        duration: '20 min',
                        calories: 120,
                        gradient: const LinearGradient(colors: [coral, orange]),
                        onTap: () {
                          _openWorkout(
                            context,
                            'Yoga',
                            Icons.self_improvement_rounded,
                            '20 min',
                            120,
                          );
                        },
                      )
                      .animate()
                      .fadeIn(delay: 360.ms, duration: 500.ms)
                      .slideY(
                        begin: 0.25,
                        end: 0,
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ),
                ],
              ),

              const SizedBox(height: 22),

              // Tip card
              _buildWorkoutTip(),
            ],
          ),
        ),
      ),
    );
  }

  void _openWorkout(
    BuildContext context,
    String name,
    IconData icon,
    String duration,
    int calories,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutDetailScreen(
          workoutName: name,
          workoutIcon: icon,
          duration: duration,
          calories: calories,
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
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withValues(alpha: 0.06),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.brown.shade700, size: 23),
        ),
      ),
    );
  }

  Widget _buildWorkoutTip() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.65),
                Colors.white.withValues(alpha: 0.35),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [coral, peach]),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stay consistent',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.brown.shade900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Small workouts add up to big results.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.brown.shade600,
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
}

class WorkoutCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String duration;
  final int calories;
  final Gradient gradient;
  final VoidCallback onTap;

  const WorkoutCard({
    super.key,
    required this.icon,
    required this.title,
    required this.duration,
    required this.calories,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<WorkoutCard> createState() => _WorkoutCardState();
}

class _WorkoutCardState extends State<WorkoutCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _pressed = true;
          });
        },
        onTapCancel: () {
          setState(() {
            _pressed = false;
          });
        },
        onTapUp: (_) {
          setState(() {
            _pressed = false;
          });

          widget.onTap();
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.78),
                    Colors.white.withValues(alpha: 0.42),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.9),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withValues(alpha: 0.08),
                    blurRadius: 22,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      gradient: widget.gradient,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
  widget.icon,
  color: Colors.white,
  size: 29,
)
    .animate(
      onPlay: (controller) => controller.repeat(reverse: true),
    )
    .scale(
      begin: const Offset(0.92, 0.92),
      end: const Offset(1.08, 1.08),
      duration: 900.ms,
      curve: Curves.easeInOut,
    )
    .rotate(
      begin: -0.02,
      end: 0.02,
      duration: 900.ms,
      curve: Curves.easeInOut,
    ),
                  ),

                  const Spacer(),

                  // Workout name
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.brown.shade900,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Duration + calories
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: Colors.brown.shade500,
                      ),

                      const SizedBox(width: 4),

                      Text(
                        widget.duration,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.brown.shade500,
                        ),
                      ),

                      const Spacer(),

                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: Colors.brown.shade500,
                      ),

                      const SizedBox(width: 3),

                      Text(
                        '${widget.calories}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.brown.shade600,
                        ),
                      ),
                    ],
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
