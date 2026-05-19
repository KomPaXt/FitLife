import 'package:shared_preferences/shared_preferences.dart';

class AppData {
  static int userId = 0;

  static String name = 'User';

  static int dailyCalories = 2000;
  static int dailyProtein = 120;
  static int dailyCarbs = 250;
  static int dailyFat = 70;


  static int caloriesEaten = 0;
  static int proteinEaten = 0;
  static int carbsEaten = 0;
  static int fatEaten = 0;

  static int weight = 72;
  static int age = 20;
  static int height = 170;
  static String sex = 'Male';
  static String activity = 'Moderate';
  static String goal = 'Maintain weight';
  static bool hasProfile = false;

  static bool isPremium = false;
  static bool freeTrialActive = false;

  static String trialStartDate = '';

  static int workoutsCompleted = 0;
  static int currentStreak = 0;
  static String lastWorkoutDate = '';

  static int xp = 0;
  static int level = 1;

  static List<String> chatbotHistory = [];

  static int remainingInt(int target, int consumed) {
    final left = target - consumed;
    return left < 0 ? 0 : left;
  }

  static double cappedProgress(int consumed, int target) {
    if (target <= 0) return 0;
    return (consumed / target).clamp(0, 1).toDouble();
  }

  static String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setInt('dailyCalories', dailyCalories);
    await prefs.setInt('dailyProtein', dailyProtein);
    await prefs.setInt('dailyCarbs', dailyCarbs);
    await prefs.setInt('dailyFat', dailyFat);
    await prefs.setInt('caloriesEaten', caloriesEaten);
    await prefs.setInt('proteinEaten', proteinEaten);
    await prefs.setInt('carbsEaten', carbsEaten);
    await prefs.setInt('fatEaten', fatEaten);
    await prefs.setInt('weight', weight);
    await prefs.setString('goal', goal);
    await prefs.setBool('hasProfile', hasProfile);
    await prefs.setInt('userId', userId);
    await prefs.setBool('isPremium', isPremium);
    await prefs.setBool('freeTrialActive', freeTrialActive);
    await prefs.setString('trialStartDate', trialStartDate);
    await prefs.setInt('age', age);
    await prefs.setInt('height', height);
    await prefs.setString('sex', sex);
    await prefs.setString('activity', activity);
    await prefs.setInt('workoutsCompleted', workoutsCompleted);
    await prefs.setInt('currentStreak', currentStreak);
    await prefs.setString('lastWorkoutDate', lastWorkoutDate);
    await prefs.setInt('xp', xp);
    await prefs.setInt('level', level);
    await prefs.setStringList('chatbotHistory', chatbotHistory);
  }

  static Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    name = prefs.getString('name') ?? 'User';
    dailyCalories = prefs.getInt('dailyCalories') ?? 2000;
    dailyProtein = prefs.getInt('dailyProtein') ?? 120;
    dailyCarbs = prefs.getInt('dailyCarbs') ?? 250;
    dailyFat = prefs.getInt('dailyFat') ?? 70;
    caloriesEaten = prefs.getInt('caloriesEaten') ?? 0;
    proteinEaten = prefs.getInt('proteinEaten') ?? 0;
    carbsEaten = prefs.getInt('carbsEaten') ?? 0;
    fatEaten = prefs.getInt('fatEaten') ?? 0;
    weight = prefs.getInt('weight') ?? 72;
    goal = prefs.getString('goal') ?? 'Maintain weight';
    hasProfile = prefs.getBool('hasProfile') ?? false;
    userId = prefs.getInt('userId') ?? 0;
    isPremium = prefs.getBool('isPremium') ?? false;
    freeTrialActive = prefs.getBool('freeTrialActive') ?? false;
    trialStartDate = prefs.getString('trialStartDate') ?? '';
    age = prefs.getInt('age') ?? 20;
    height = prefs.getInt('height') ?? 170;
    sex = prefs.getString('sex') ?? 'Male';
    activity = prefs.getString('activity') ?? 'Moderate';
    workoutsCompleted = prefs.getInt('workoutsCompleted') ?? 0;
    currentStreak = prefs.getInt('currentStreak') ?? 0;
    lastWorkoutDate = prefs.getString('lastWorkoutDate') ?? '';
    xp = prefs.getInt('xp') ?? 0;
    level = prefs.getInt('level') ?? 1;
    chatbotHistory = prefs.getStringList('chatbotHistory') ?? [];
  }

  static Future<void> resetDailyIntake() async {
    caloriesEaten = 0;
    proteinEaten = 0;
    carbsEaten = 0;
    fatEaten = 0;
    await saveData();
  }

  static bool canUsePremiumFeatures() {
    if (isPremium) return true;

    if (!freeTrialActive) return false;

    if (trialStartDate.isEmpty) return false;

    final startDate = DateTime.tryParse(trialStartDate);

    if (startDate == null) return false;

    final now = DateTime.now();
    final daysUsed = now.difference(startDate).inDays;

    return daysUsed < 30;
  }

  static int getTrialDaysLeft() {
    if (trialStartDate.isEmpty) return 0;

    final start = DateTime.tryParse(trialStartDate);
    if (start == null) return 0;

    final used = DateTime.now().difference(start).inDays;
    final left = 30 - used;

    return left < 0 ? 0 : left;
  }

  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    userId = 0;
    name = 'User';

    dailyCalories = 2000;
    dailyProtein = 120;
    dailyCarbs = 250;
    dailyFat = 70;

    caloriesEaten = 0;
    proteinEaten = 0;
    carbsEaten = 0;
    fatEaten = 0;

    weight = 72;
    age = 20;
    height = 170;
    sex = 'Male';
    activity = 'Moderate';
    goal = 'Maintain weight';
    hasProfile = false;

    isPremium = false;
    freeTrialActive = false;
    trialStartDate = '';

    workoutsCompleted = 0;
    currentStreak = 0;
    lastWorkoutDate = '';

    xp = 0;
    level = 1;

    chatbotHistory = [];
  }

  static Future<void> completeWorkout() async {
    final today = DateTime.now();
    final todayText = _dateKey(today);

    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayText = _dateKey(yesterday);

    if (lastWorkoutDate != todayText) {
      if (lastWorkoutDate == yesterdayText) {
        currentStreak++;
      } else {
        currentStreak = 1;
      }

      lastWorkoutDate = todayText;
    }

    workoutsCompleted++;
    xp += 100;

    final newLevel = (xp ~/ 500) + 1;
    if (newLevel > level) {
      level = newLevel;
    }

    await saveData();
  }
}
