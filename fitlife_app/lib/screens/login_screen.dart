import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../services/api_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/section_title.dart';
import 'main_navigation.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter email and password')),
      );
      return;
    }

    setState(() => isLoading = true);

    final response = await ApiService.loginUser(
      email: email,
      password: password,
    );

    if (!mounted) return;

    setState(() => isLoading = false);

    if (response == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot connect to backend')),
      );
      return;
    }

    if (response['user'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Login failed'),
        ),
      );
      return;
    }

    final user = response['user'] as Map<String, dynamic>;

    AppData.userId = user['id'];
    AppData.name = user['name'] ?? 'User';
    AppData.weight = user['weight'] ?? 72;
    AppData.goal = user['goal'] ?? 'Maintain weight';
    AppData.age = user['age'] ?? 20;
    AppData.height = user['height'] ?? 170;
    AppData.sex = user['sex'] ?? 'Male';

    AppData.dailyCalories = user['dailyCalories'] ?? 2000;
    AppData.dailyProtein = user['dailyProtein'] ?? 120;

    // Temporary until backend stores dailyCarbs and dailyFat.
    AppData.dailyFat = ((AppData.dailyCalories * 0.25) / 9).round();
    AppData.dailyCarbs =
        ((AppData.dailyCalories - (AppData.dailyProtein * 4) - (AppData.dailyFat * 9)) / 4)
            .round();

    AppData.hasProfile = true;

    await AppData.saveData();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Login',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Welcome back 👋',
            subtitle: 'Login to continue your FitLife journey',
          ),

          const SizedBox(height: 24),

          inputField(
            controller: emailController,
            label: 'Email',
            icon: Icons.email_outlined,
          ),

          inputField(
            controller: passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscure: true,
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: isLoading ? null : login,
              child: Text(
                isLoading ? 'Logging in...' : 'Login',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupScreen()),
              );
            },
            child: const Text('Create new account'),
          ),
        ],
      ),
    );
  }
}