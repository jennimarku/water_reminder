import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';

void main() {
  runApp(const HydroTrackApp());
}

class HydroTrackApp extends StatelessWidget {
  const HydroTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HydroTrack',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int weightKg = 60;
  int waterConsumed = 0;
  int dailyGoal = 2100;

  final TextEditingController weightController = TextEditingController();

  String get todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDate = prefs.getString('lastDate') ?? '';
    final today = todayKey;

    setState(() {
      weightKg = prefs.getInt('weightKg') ?? 60;
      dailyGoal = weightKg * 35;
      weightController.text = weightKg.toString();

      if (savedDate == today) {
        waterConsumed = prefs.getInt('water_$today') ?? 0;
      } else {
        waterConsumed = 0;
        prefs.setString('lastDate', today);
      }
    });
  }

  Future<void> saveWater() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('water_$todayKey', waterConsumed);
    prefs.setString('lastDate', todayKey);
  }

  Future<void> saveWeight(int value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('weightKg', value);
  }

  void updateWeight(String value) {
    final parsed = int.tryParse(value);
    if (parsed == null || parsed < 30 || parsed > 200) return;

    setState(() {
      weightKg = parsed;
      dailyGoal = weightKg * 35;
      if (waterConsumed > dailyGoal) {
        waterConsumed = dailyGoal;
      }
    });

    saveWeight(parsed);
    saveWater();
  }

  void addWater(int amount) {
    setState(() {
      waterConsumed += amount;
      if (waterConsumed > dailyGoal) {
        waterConsumed = dailyGoal;
      }
    });
    saveWater();
  }

  void resetWater() {
    setState(() {
      waterConsumed = 0;
    });
    saveWater();
  }

  double get progress =>
      dailyGoal == 0 ? 0 : waterConsumed / dailyGoal;

  @override
  Widget build(BuildContext context) {
    final todayText =
        DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFF9FBFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                /// HEADER
                Text(
                  todayText,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                /// DAILY GOAL
                card(
                  title: 'Daily Hydration Goal',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('Your weight:'),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 80,
                            child: TextField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              onChanged: updateWeight,
                              decoration: const InputDecoration(
                                suffixText: 'kg',
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$dailyGoal ml recommended',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                /// PROGRESS
                Column(
                  children: [
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        backgroundColor: Colors.blue.shade100,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${dailyGoal - waterConsumed} ml left',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    TextButton(
                      onPressed: resetWater,
                      child: const Text('Reset today'),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// BUTTONS
                Row(
                  children: [
                    waterButton('+250', () => addWater(250)),
                    waterButton('+500', () => addWater(500)),
                    waterButton('+750', () => addWater(750)),
                  ],
                ),

                const SizedBox(height: 20),

                /// CALENDAR (NO OVERFLOW)
                card(
                  title: 'Hydration Calendar',
                  child: TableCalendar(
                    focusedDay: DateTime.now(),
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2030),
                    headerStyle: const HeaderStyle(
                      titleCentered: true,
                      formatButtonVisible: false,
                    ),
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget waterButton(String label, VoidCallback onTap) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: ElevatedButton(
          onPressed: onTap,
          child: Text('$label ml'),
        ),
      ),
    );
  }

  Widget card({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

