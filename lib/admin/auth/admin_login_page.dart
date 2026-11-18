
import 'package:flutter/material.dart';

// FIX: Import the Admin Dashboard page
import '../dashboard/admin_dashboard_page.dart';

const Color navy = Color(0xFF101027);
const Color purple = Color(0xFF6935DC);
const Color lightPurple = Color(0xFF8555F5);

// ==========================================
// ADMIN WELCOME PAGE
// ==========================================

class AdminWelcomePage extends StatelessWidget {
  const AdminWelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _ShareTripBackground(),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 30,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // SHARETRIP LOGO
                      Container(
                        height: 76,
                        width: 76,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [lightPurple, purple],
                          ),
                          borderRadius:
                              BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: purple.withOpacity(0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.route_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),

                      const SizedBox(height: 26),

                      // TAGLINE
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius:
                              BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.10),
                          ),
                        ),
                        child: const Text(
                          'CAMPUS MOBILITY, SIMPLIFIED',
                          style: TextStyle(
                            color: Color(0xFFBDBBE4),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // APP NAME
                      const Text(
                        'ShareTrip',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 29,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Safe, affordable campus commutes with '
                        'verified CMDI students and staff.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFE3E1F5),
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 44),

                      // LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                lightPurple,
                                Color(0xFF5919C9),
                              ],
                            ),
                            borderRadius:
                                BorderRadius.circular(13),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminLoginPage(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(13),
                              ),
                            ),
                            child: const Text(
                              'Log In',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 58),

                      const Text(
                        'CMDI Main Campus · Bay, Laguna',
                        style: TextStyle(
                          color: Color(0xFFAAA7D4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// ADMIN LOGIN PAGE
// ==========================================

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() =>
      _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;

  String? errorMessage;

  // TEMPORARY DEMO CREDENTIALS
  // Firebase authentication will replace these later.
  static const String demoEmail = 'admin@sharetrip.com';
  static const String demoPassword = '123456';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // LOGIN FUNCTION
  void login() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    // Check demo credentials
    if (email != demoEmail ||
        password != demoPassword) {
      setState(() {
        errorMessage = 'Incorrect email or password.';
      });
      return;
    }

    // Open Admin Dashboard
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminDashboardPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _ShareTripBackground(),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 420,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        // BACK BUTTON
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: () =>
                                Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        const Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 65,
                          color: Color(0xFF986BFF),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Welcome Back!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Sign in to your ShareTrip Admin account.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFD0CDEB),
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 38),

                        // EMAIL LABEL
                        const Text(
                          'Email Address',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // EMAIL FIELD
                        TextFormField(
                          controller: emailController,
                          keyboardType:
                              TextInputType.emailAddress,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                          decoration: _inputDecoration(
                            'Enter your email',
                            Icons.email_outlined,
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Email is required.';
                            }

                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'Enter a valid email.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 22),

                        // PASSWORD LABEL
                        const Text(
                          'Password',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // PASSWORD FIELD
                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                          decoration: _inputDecoration(
                            'Enter your password',
                            Icons.lock_outline,
                          ).copyWith(
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.white70,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword =
                                      !obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.isEmpty) {
                              return 'Password is required.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),



                        const SizedBox(height: 12),

                        const SizedBox(height: 25),

                        // ERROR MESSAGE
                        if (errorMessage != null) ...[
                        Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            ),
                        ),
                        const SizedBox(height: 15),
                        ],

                        // LOGIN BUTTON
                        SizedBox(
                        height: 52,
                        child: ElevatedButton(
                            onPressed: login,
                            style: ElevatedButton.styleFrom(
                            backgroundColor: purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                            ),
                            ),
                            child: const Text(
                            'LOG IN',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                            ),
                            ),
                        ),
                        ),

                        const SizedBox(height: 30),

                        const Text(
                          'ShareTrip Administrator Portal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFAAA7D4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TEXT FIELD DESIGN
  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Colors.white54,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: Colors.white70,
      ),
      filled: true,
      fillColor: Colors.white.withOpacity(0.07),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.white.withOpacity(0.15),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: lightPurple,
          width: 1.5,
        ),
      ),
    );
  }
}

// ==========================================
// SHARED BACKGROUND
// ==========================================

class _ShareTripBackground extends StatelessWidget {
  const _ShareTripBackground();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0C0D20),
                  Color(0xFF191638),
                  Color(0xFF392276),
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),

          Positioned(
            top: -105,
            right: -110,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: -145,
            left: -115,
            child: Container(
              width: 330,
              height: 330,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
