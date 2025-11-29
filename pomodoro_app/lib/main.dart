import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pomodoro Timer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0E27),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      home: const PomodoroHome(),
    );
  }
}

class PomodoroHome extends StatefulWidget {
  const PomodoroHome({super.key});

  @override
  State<PomodoroHome> createState() => _PomodoroHomeState();
}

class _PomodoroHomeState extends State<PomodoroHome> with TickerProviderStateMixin {
  static const focusTime = 25 * 60;
  static const breakTime = 5 * 60;

  late int remainingSeconds;
  bool isRunning = false;
  bool isFocusMode = true;
  Timer? timer;
  
  int completedPomodoros = 0;
  int totalFocusTime = 0;

  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    remainingSeconds = focusTime;
    
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    _scaleController.dispose();
    super.dispose();
  }

  void startTimer() {
    if (timer != null) timer!.cancel();
    setState(() => isRunning = true);
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
          if (isFocusMode) totalFocusTime++;
        });
      } else {
        if (isFocusMode) {
          setState(() => completedPomodoros++);
        }
        switchMode();
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingSeconds = isFocusMode ? focusTime : breakTime;
      isRunning = false;
    });
  }

  void switchMode() {
    timer?.cancel();
    setState(() {
      isFocusMode = !isFocusMode;
      remainingSeconds = isFocusMode ? focusTime : breakTime;
      isRunning = false;
    });
  }

  String formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    double progress = (isFocusMode
            ? remainingSeconds / focusTime
            : remainingSeconds / breakTime)
        .clamp(0.0, 1.0);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isFocusMode
                ? [const Color(0xFF1A1A2E), const Color(0xFF16213E)]
                : [const Color(0xFF0F3443), const Color(0xFF1A4D5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildModeIndicator(),
                        const SizedBox(height: 50),
                        _buildTimerCircle(progress),
                        const SizedBox(height: 60),
                        _buildControlButtons(),
                        const SizedBox(height: 40),
                        _buildStatistics(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Pomodoro',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isFocusMode ? Icons.work_outline : Icons.coffee_outlined,
                  size: 18,
                  color: Colors.white70,
                ),
                const SizedBox(width: 8),
                Text(
                  isFocusMode ? 'Focus' : 'Break',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: (isFocusMode 
            ? const Color(0xFFFF6B6B) 
            : const Color(0xFF4ECDC4)).withOpacity(0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isFocusMode 
              ? const Color(0xFFFF6B6B) 
              : const Color(0xFF4ECDC4),
          width: 2,
        ),
      ),
      child: Text(
        isFocusMode ? 'FOCUS SESSION' : 'BREAK TIME',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: isFocusMode 
              ? const Color(0xFFFF6B6B) 
              : const Color(0xFF4ECDC4),
        ),
      ),
    );
  }

  Widget _buildTimerCircle(double progress) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (isFocusMode 
                    ? const Color(0xFFFF6B6B) 
                    : const Color(0xFF4ECDC4)).withOpacity(0.3),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
        ),
        SizedBox(
          width: 280,
          height: 280,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 12,
            backgroundColor: Colors.white.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(
              isFocusMode 
                  ? const Color(0xFFFF6B6B) 
                  : const Color(0xFF4ECDC4),
            ),
          ),
        ),
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.05),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatTime(remainingSeconds),
                  style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 2,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRunning ? 'IN PROGRESS' : 'PAUSED',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.5,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildActionButton(
          icon: isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: isRunning ? pauseTimer : startTimer,
          isPrimary: true,
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          icon: Icons.refresh_rounded,
          onPressed: resetTimer,
          isPrimary: false,
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          icon: isFocusMode ? Icons.coffee_outlined : Icons.work_outline,
          onPressed: switchMode,
          isPrimary: false,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _scaleController.forward().then((_) => _scaleController.reverse());
          onPressed();
        },
        customBorder: const CircleBorder(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: isPrimary ? 80 : 64,
            height: isPrimary ? 80 : 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isPrimary
                  ? LinearGradient(
                      colors: isFocusMode
                          ? [const Color(0xFFFF6B6B), const Color(0xFFFF8E8E)]
                          : [const Color(0xFF4ECDC4), const Color(0xFF6FE5DB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isPrimary ? null : Colors.white.withOpacity(0.1),
              border: Border.all(
                color: isPrimary 
                    ? Colors.transparent 
                    : Colors.white.withOpacity(0.2),
                width: 1.5,
              ),
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: (isFocusMode 
                            ? const Color(0xFFFF6B6B) 
                            : const Color(0xFF4ECDC4)).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: isPrimary ? 36 : 28,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.check_circle_outline,
            label: 'Completed',
            value: completedPomodoros.toString(),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.2),
          ),
          _buildStatItem(
            icon: Icons.schedule_outlined,
            label: 'Focus Time',
            value: '${(totalFocusTime ~/ 60)}m',
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          size: 24,
          color: Colors.white.withOpacity(0.7),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.5),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}