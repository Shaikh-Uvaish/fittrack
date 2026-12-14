
import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WorkoutDetailScreen extends StatefulWidget {
  final String workoutName;
  final IconData workoutIcon;
  final String duration;
  final int calories;

  const WorkoutDetailScreen({
    super.key,
    required this.workoutName,
    required this.workoutIcon,
    required this.duration,
    required this.calories,
  });

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  static const Color coral = Color(0xFFFF9A86);
  static const Color peach = Color(0xFFFFB399);
  static const Color orange = Color(0xFFFFD6A6);
  static const Color cream = Color(0xFFFFF0BE);

  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;

  bool _isRunning = false;
  bool _isCompleted = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _totalSeconds = _convertDurationToSeconds(widget.duration);
    _remainingSeconds = _totalSeconds;
  }

  int _convertDurationToSeconds(String duration) {
    final minutes = int.tryParse(duration.split(' ').first) ?? 0;
    return minutes * 60;
  }

  void _startWorkout() {
    if (_isRunning || _isCompleted) return;

    setState(() => _isRunning = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _completeWorkout();
      }
    });
  }

  void _pauseWorkout() {
    if (!_isRunning || _isCompleted) return;

    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  Future<void> _saveWorkout() async {
    final prefs = await SharedPreferences.getInstance();

    final workout = {
      'name': widget.workoutName,
      'duration': widget.duration,
      'calories': widget.calories,
      'date': DateTime.now().toIso8601String(),
    };

    final savedWorkouts =
        prefs.getStringList('workout_history') ?? [];

    savedWorkouts.add(jsonEncode(workout));
    await prefs.setStringList('workout_history', savedWorkouts);

    final token = prefs.getString('token');

    if (token == null) {
      throw Exception('Please login again.');
    }

    final response = await http.post(
      Uri.parse('http://10.0.2.2:5000/api/workouts'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'workoutName': widget.workoutName,
        'duration': _totalSeconds ~/ 60,
        'calories': widget.calories,
        'date': DateTime.now().toIso8601String(),
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to save workout to server.');
    }
  }

  Future<void> _completeWorkout() async {
    if (_isCompleted || _isSaving) return;

    _timer?.cancel();

    setState(() {
      _isRunning = false;
      _isSaving = true;
    });

    try {
      await _saveWorkout();

      if (!mounted) return;

      setState(() {
        _remainingSeconds = 0;
        _isCompleted = true;
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout saved successfully!')),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Workout save failed: $error')),
      );
    }
  }

  String _formatTime() {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _totalSeconds == 0
        ? 0.0
        : 1 - (_remainingSeconds / _totalSeconds);

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildWorkoutIntro(),
              const SizedBox(height: 28),
              _buildTimerCard(progress),
              const SizedBox(height: 22),
              _buildWorkoutStats(),
              const SizedBox(height: 26),
              _buildActionButton(),
              const SizedBox(height: 12),
              if (!_isCompleted)
                Text(
                  _isSaving
                      ? 'Saving your workout...'
                      : _isRunning
                          ? 'Keep going — you are doing great!'
                          : 'Take a deep breath and get ready.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.brown.shade500,
                  ),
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
        _buildGlassButton(
          icon: Icons.arrow_back_rounded,
          onTap: () => Navigator.pop(context),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            'Workout Session',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.brown.shade900,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Icon(widget.workoutIcon, size: 20, color: coral),
        ),
      ],
    );
  }

  Widget _buildWorkoutIntro() {
    return Column(
      children: [
        Container(
          height: 76,
          width: 76,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [coral, peach, orange],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: coral.withValues(alpha: 0.25),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Icon(widget.workoutIcon, color: Colors.white, size: 36)
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                begin: const Offset(0.94, 0.94),
                end: const Offset(1.06, 1.06),
                duration: 900.ms,
                curve: Curves.easeInOut,
              ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.workoutName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Colors.brown.shade900,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${widget.duration} • ${widget.calories} kcal',
          style: TextStyle(fontSize: 14, color: Colors.brown.shade600),
        ),
      ],
    );
  }

  Widget _buildTimerCard(double progress) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.75),
                Colors.white.withValues(alpha: 0.38),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withValues(alpha: 0.09),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                _isCompleted
                    ? 'SESSION COMPLETE'
                    : _isRunning
                        ? 'WORKOUT IN PROGRESS'
                        : 'READY TO GO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: coral,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 210,
                width: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 190,
                      width: 190,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: Colors.brown.withValues(alpha: 0.07),
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(coral),
                      ),
                    ),
                    Container(
                      height: 158,
                      width: 158,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.45),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              _isCompleted ? '✓' : _formatTime(),
                              key: ValueKey(
                                _isCompleted ? 'completed' : _formatTime(),
                              ),
                              style: TextStyle(
                                fontSize: _isCompleted ? 58 : 42,
                                fontWeight: FontWeight.w800,
                                color: _isCompleted
                                    ? coral
                                    : Colors.brown.shade900,
                                letterSpacing: -1,
                              ),
                            ),
                          ),
                          if (!_isCompleted) ...[
                            const SizedBox(height: 2),
                            Text(
                              'remaining',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.brown.shade500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _isCompleted
                    ? 'Great job! You completed your workout.'
                    : _isRunning
                        ? 'Stay focused and keep moving.'
                        : 'Ready when you are.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.brown.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutStats() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoCard(
            icon: Icons.schedule_rounded,
            title: 'Duration',
            value: widget.duration,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildInfoCard(
            icon: Icons.local_fire_department_rounded,
            title: 'Calories',
            value: '${widget.calories} kcal',
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: coral.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 20, color: coral),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.brown.shade500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.brown.shade900,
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

  Widget _buildActionButton() {
    if (_isCompleted) {
      return SizedBox(
        width: double.infinity,
        height: 60,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.check_rounded),
          label: const Text('Done'),
          style: ElevatedButton.styleFrom(
            backgroundColor: coral,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: _isSaving
                  ? null
                  : _isRunning
                      ? _pauseWorkout
                      : _startWorkout,
              icon: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _isRunning
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
              label: Text(
                _isSaving
                    ? 'Saving...'
                    : _isRunning
                        ? 'Pause'
                        : _remainingSeconds == _totalSeconds
                            ? 'Start Workout'
                            : 'Resume',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: coral,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        if (_isRunning) ...[
          const SizedBox(width: 12),
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.85)),
            ),
            child: IconButton(
              onPressed: _isSaving ? null : _completeWorkout,
              icon: Icon(Icons.check_rounded, color: Colors.brown.shade800),
              tooltip: 'Complete workout',
            ),
          ),
        ],
      ],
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
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 46,
          width: 46,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
          ),
          child: Icon(icon, size: 22, color: Colors.brown.shade700),
        ),
      ),
    );
  }
}
