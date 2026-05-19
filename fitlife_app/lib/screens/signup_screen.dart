import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/section_title.dart';
import 'body_info_screen.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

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

    return AppScaffold(
      title: 'Create Account',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Let’s build your profile 💪',
            subtitle: 'Create your account and unlock your personalized plan',
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7C3AED),
                  Color(0xFF2563EB),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.person_add_alt_1, color: Colors.white, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Your data helps FitLife calculate accurate calories, macros, and future coaching.',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          inputField(
            controller: nameController,
            label: 'Full name',
            icon: Icons.person_outline,
          ),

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

          const SizedBox(height: 22),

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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BodyInfoScreen(
                      userData: {
                        'name': nameController.text.trim(),
                        'email': emailController.text.trim(),
                        'password': passwordController.text.trim(),
                      },
                    ),
                  ),
                );
              },
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}