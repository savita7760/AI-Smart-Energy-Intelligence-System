import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';

// Laptop testing: open the reset email on the same laptop.
const String resetRedirectUrl = 'https://something.netlify.app/?flow=recovery';
// Tracks whether the app is currently handling a password recovery flow.
final ValueNotifier<bool> passwordRecoveryNotifier = ValueNotifier<bool>(false);

// COLOUR PALETTE

const Color primaryColor = Color(0xFF0F766E); // deep teal
const Color primaryTint = Color(0xFFE3F4EF);

const Color pageBackground = Color(0xFFF6F8F5);
const Color cardWhite = Color(0xFFFFFFFF);

const Color lightGrey = Color(0xFFE6EBE8);
const Color textGrey = Color(0xFF1F2933);

const Color green = Color(0xFF16A34A); // ON status
const Color lightGreen = Color(0xFFE4F6EA);

const Color orange = Color(0xFFF59E0B); // warm accent
const Color purple = Color(0xFF7C3AED);

const Color coral = Color(0xFFDC4A3D); // OFF / stop
const Color paleYellow = Color(0xFFFFF5DC);

const Color headingBlack = Color(0xFF111827);
const Color darkTeal = Color(0xFF134E4A);

const List<Color> applianceColors = [
  Color(0xFF0F766E), // teal
  Color(0xFFD97706), // amber
  Color(0xFFC2410C), // burnt orange
  Color(0xFF4D7C0F), // olive green
  Color(0xFF9D174D), // berry
  Color(0xFF0E7490), // cyan
  Color(0xFF92400E), // brown
  Color(0xFF6D28D9), // violet
];

const List<Color> chartColors = [
  Color(0xFF0F766E),
  Color(0xFFD97706),
  Color(0xFF4D7C0F),
  Color(0xFFC2410C),
  Color(0xFF9D174D),
  Color(0xFF0E7490),
  Color(0xFF92400E),
  Color(0xFF6D28D9),
  Color(0xFF0D9488),
  Color(0xFFCA8A04),
  Color(0xFF15803D),
  Color(0xFFBE123C),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  final client = Supabase.instance.client;

  // Supabase processes the PKCE callback during initialization. The recovery
  // event may happen before runApp(), so check the URL and session here too.
  final isRecoveryUrl =
      kIsWeb && Uri.base.queryParameters['flow'] == 'recovery';
  passwordRecoveryNotifier.value =
      isRecoveryUrl && client.auth.currentSession != null;

  // Listen for future recovery and sign-out events.
  client.auth.onAuthStateChange.listen((data) {
    if (data.event == AuthChangeEvent.passwordRecovery) {
      passwordRecoveryNotifier.value = true;
    } else if (data.event == AuthChangeEvent.signedOut) {
      passwordRecoveryNotifier.value = false;
    }
  });

  runApp(const SmartEnergyApp());
}

class SmartEnergyApp extends StatelessWidget {
  const SmartEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Smart Energy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          secondary: green,
          surface: Colors.white,
          onSurface: textGrey,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: headingBlack,
          ),
          displayMedium: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: headingBlack,
          ),
          headlineSmall: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: headingBlack,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: headingBlack,
          ),
          titleMedium: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: textGrey,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: textGrey),
          bodyMedium: TextStyle(fontSize: 15, color: textGrey),
          bodySmall: TextStyle(fontSize: 14, color: textGrey),
          labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          iconTheme: IconThemeData(color: Colors.white),
          surfaceTintColor: primaryColor,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFD8E3DE), width: 1),
          ),
        ),
        iconTheme: const IconThemeData(color: primaryColor),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          labelStyle: const TextStyle(
            color: textGrey,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          hintStyle: const TextStyle(color: Color(0xFF5B6B66), fontSize: 15),
          prefixIconColor: primaryColor,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFBFD3CB), width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFB5C4BE),
            disabledForegroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            side: const BorderSide(color: primaryColor, width: 1.5),
            minimumSize: const Size(48, 48),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? primaryColor
                : Colors.white,
          ),
          checkColor: const WidgetStatePropertyAll(Colors.white),
          side: const BorderSide(color: primaryColor, width: 1.5),
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: primaryColor,
          thumbColor: primaryColor,
          inactiveTrackColor: Color(0xFFD5E4DD),
          overlayColor: Color(0x220F766E),
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: const Color(0xFF1F2933),
          contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ==================================================
// AUTHENTICATION GATE
// ==================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: passwordRecoveryNotifier,
      builder: (context, isRecovery, child) {
        if (isRecovery) {
          return const UpdatePasswordPage();
        }

        return StreamBuilder<AuthState>(
          stream: Supabase.instance.client.auth.onAuthStateChange,
          builder: (context, snapshot) {
            final loggedIn =
                Supabase.instance.client.auth.currentSession != null;

            if (loggedIn) {
              return const BuildingSelectionPage();
            }

            return const LoginPage();
          },
        );
      },
    );
  }
}

// ==================================================
// COMMON WIDGETS
// ==================================================

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

// Turns simple markdown from the AI (**bold**, "* " bullets) into styled text.
TextSpan formatAiReply(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final lines = text.split('\n');
  for (var i = 0; i < lines.length; i++) {
    var line = lines[i];
    final bullet = RegExp(r'^(\s*)[*\-]\s+(.*)$').firstMatch(line);
    if (bullet != null) {
      final indent = bullet.group(1)!.length >= 2 ? '      ' : '';
      line = '$indent•  ${bullet.group(2)}';
    }
    // remove stray single * (italic markers) but keep ** for bold
    line = line.replaceAll(RegExp(r'(?<!\*)\*(?!\*)'), '');
    final parts = line.split('**');
    for (var j = 0; j < parts.length; j++) {
      if (parts[j].isEmpty) continue;
      spans.add(
        TextSpan(
          text: parts[j],
          style: j.isOdd ? const TextStyle(fontWeight: FontWeight.w800) : null,
        ),
      );
    }
    if (i < lines.length - 1) spans.add(const TextSpan(text: '\n'));
  }
  return TextSpan(style: base, children: spans);
}

Widget pageHeader(String title, String subtitle, IconData icon) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF0F766E), Color(0xFF14937F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x240F766E),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: Colors.white, size: 32),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 14,
                  height: 1.3,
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

// ==================================================
// PAGE 1: LOGIN
// ==================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool obscure = true;

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage(context, 'Enter your email and password');
      return;
    }

    setState(() => loading = true);

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // AuthGate opens BuildingSelectionPage after login.
    } on AuthException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (e) {
      if (mounted) showMessage(context, 'Login error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Container(
                decoration: BoxDecoration(
                  color: cardWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFD5E8E7), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD8E8E3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(25, 28, 25, 20),
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 34,
                            backgroundColor: primaryColor,
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 42,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Sign In',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: textGrey,
                            ),
                          ),
                          const SizedBox(height: 25),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: 'Enter Your Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: passwordController,
                            obscureText: obscure,
                            decoration: InputDecoration(
                              hintText: 'Enter Your Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: primaryColor,
                                ),
                                onPressed: () {
                                  setState(() => obscure = !obscure);
                                },
                              ),
                            ),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: loading ? null : login,
                              child: Text(
                                loading ? 'Signing In...' : 'Sign In',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      color: const Color(0xFFF1F3F2),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'New User? ',
                            style: TextStyle(color: textGrey),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Create an Account',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// REGISTRATION PAGE
// ==================================================

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;

  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty || confirmController.text.isEmpty) {
      showMessage(context, 'Please fill all fields');
      return;
    }

    if (password.length < 6) {
      showMessage(context, 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmController.text) {
      showMessage(context, 'Passwords do not match');
      return;
    }

    setState(() => loading = true);

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (response.session != null) {
        showMessage(context, 'Account created successfully');
      } else {
        showMessage(
          context,
          'Account created. Check your email if confirmation is enabled.',
        );
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (e) {
      if (mounted) showMessage(context, 'Registration error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Create Account')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              color: cardWhite,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Icon(
                      Icons.person_add_alt_1,
                      size: 65,
                      color: primaryColor,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Create Your Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        color: textGrey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 25),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: Icon(Icons.lock_reset),
                      ),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton(
                      onPressed: loading ? null : register,
                      child: Text(
                        loading ? 'Creating Account...' : 'CREATE ACCOUNT',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// FORGOT PASSWORD PAGE
// ==================================================

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();
  bool loading = false;

  Future<void> sendResetLink() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      showMessage(context, 'Enter your registered email');
      return;
    }

    setState(() => loading = true);

    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? resetRedirectUrl : null,
      );

      if (mounted) {
        showMessage(context, 'Password reset email sent. Check your inbox.');
      }
    } on AuthException catch (e) {
      if (mounted) showMessage(context, e.message);
    } catch (e) {
      if (mounted) showMessage(context, 'Reset error: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Card(
              color: cardWhite,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Icon(
                      Icons.mark_email_read,
                      size: 70,
                      color: primaryColor,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Reset Your Password',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textGrey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Enter your registered email address to receive a reset link.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textGrey),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Registered Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: loading ? null : sendResetLink,
                      child: Text(loading ? 'Sending...' : 'SEND RESET LINK'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// UPDATE PASSWORD PAGE
// Only new password and confirm password are shown.
// ==================================================

class UpdatePasswordPage extends StatefulWidget {
  const UpdatePasswordPage({super.key});

  @override
  State<UpdatePasswordPage> createState() => _UpdatePasswordPageState();
}

class _UpdatePasswordPageState extends State<UpdatePasswordPage> {
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool loading = false;
  bool obscure1 = true;
  bool obscure2 = true;

  Future<void> updatePassword() async {
    final password = passwordController.text.trim();
    final confirmPassword = confirmController.text.trim();

    if (password.length < 6) {
      showMessage(context, 'Password must be at least 6 characters');
      return;
    }

    if (password != confirmPassword) {
      showMessage(context, 'Passwords do not match');
      return;
    }

    setState(() => loading = true);

    try {
      final client = Supabase.instance.client;

      if (client.auth.currentSession == null) {
        throw const AuthException(
          'Password reset session expired. Please request a new reset link.',
        );
      }

      await client.auth.updateUser(UserAttributes(password: password));

      await client.auth.signOut();

      if (!mounted) return;

      showMessage(context, 'Password updated successfully!');
    } on AuthException catch (e) {
      if (mounted) {
        showMessage(context, e.message);
      }
    } catch (e) {
      if (mounted) {
        showMessage(context, 'Update error: $e');
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                color: cardWhite,
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: lightGreen,
                        child: Icon(
                          Icons.lock_reset,
                          color: primaryColor,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Update Password',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: textGrey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Create a new password for your account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: textGrey),
                      ),
                      const SizedBox(height: 25),

                      TextField(
                        controller: passwordController,
                        obscureText: obscure1,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscure1
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: primaryColor,
                            ),
                            onPressed: () {
                              setState(() => obscure1 = !obscure1);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: confirmController,
                        obscureText: obscure2,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: const Icon(Icons.lock_reset),
                          suffixIcon: IconButton(
                            icon: Icon(
                              obscure2
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: primaryColor,
                            ),
                            onPressed: () {
                              setState(() => obscure2 = !obscure2);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      ElevatedButton(
                        onPressed: loading ? null : updatePassword,
                        child: Text(
                          loading ? 'Updating...' : 'UPDATE PASSWORD',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// PAGE 2: BUILDING TYPE SELECTION
// ToggleButtons allow only one building type.
// ==================================================

class BuildingSelectionPage extends StatefulWidget {
  const BuildingSelectionPage({super.key});

  @override
  State<BuildingSelectionPage> createState() => _BuildingSelectionPageState();
}

class _BuildingSelectionPageState extends State<BuildingSelectionPage> {
  final List<String> buildingTypes = ['House', 'Shop', 'College / Institute'];

  final List<IconData> buildingIcons = [Icons.home, Icons.store, Icons.school];

  int selectedBuilding = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Building Selection'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          pageHeader(
            'Welcome!',
            'Choose the type of building you want to monitor.',
            Icons.energy_savings_leaf,
          ),
          const SizedBox(height: 25),
          const Text(
            'SELECT BUILDING TYPE',
            style: TextStyle(
              color: textGrey,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 15),

          ...List.generate(buildingTypes.length, (index) {
            final isSelected = selectedBuilding == index;

            return GestureDetector(
              onTap: () {
                setState(() => selectedBuilding = index);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isSelected ? primaryTint : cardWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? primaryColor : lightGrey,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundColor: isSelected ? primaryColor : lightGrey,
                      child: Icon(
                        buildingIcons[index],
                        color: isSelected ? Colors.white : primaryColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        buildingTypes[index],
                        style: const TextStyle(
                          color: textGrey,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? primaryColor : Colors.grey,
                      size: 25,
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ComponentSelectionPage(
                    buildingType: buildingTypes[selectedBuilding],
                  ),
                ),
              );
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('CONTINUE'),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// APPLIANCE AND INDIVIDUAL UNIT MODELS
// ==================================================

class ApplianceUnit {
  final int number;
  bool isOn = false;
  DateTime? startedAt;
  double completedHours = 0;
  final List<DateTime> startTimes = [];
  final List<DateTime> stopTimes = [];

  ApplianceUnit(this.number);

  double get totalHours {
    final live = isOn && startedAt != null
        ? DateTime.now().difference(startedAt!).inSeconds / 3600.0
        : 0.0;
    return completedHours + live;
  }

  void turnOn() {
    if (isOn) return;
    startedAt = DateTime.now();
    startTimes.add(startedAt!);
    isOn = true;
  }

  void turnOff() {
    if (!isOn || startedAt == null) return;
    final now = DateTime.now();
    completedHours += now.difference(startedAt!).inSeconds / 3600.0;
    stopTimes.add(now);
    startedAt = null;
    isOn = false;
  }

  String get durationLabel {
    final seconds = (totalHours * 3600).floor();
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m ${s.toString().padLeft(2, '0')}s';
  }

  String formatTime(DateTime? value) {
    if (value == null) return '--';
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}

class ApplianceType {
  final String name;
  final int watts;
  final IconData icon;
  final List<ApplianceUnit> units = [];

  ApplianceType({required this.name, required this.watts, required this.icon});

  int get quantity => units.length;
  int get activeUnits => units.where((u) => u.isOn).length;
  double get totalHours => units.fold(0.0, (sum, u) => sum + u.totalHours);
  double get energyKwh => watts * totalHours / 1000.0;
  double get connectedWatts => (watts * activeUnits).toDouble();

  void setQuantity(int value) {
    final safeValue = value.clamp(0, 30);
    while (units.length < safeValue) {
      units.add(ApplianceUnit(units.length + 1));
    }
    while (units.length > safeValue) {
      final last = units.last;
      if (last.isOn) last.turnOff();
      units.removeLast();
    }
  }
}

// ==================================================
// PAGE 3: SELECT APPLIANCE TYPES
// Tap a tile to select / unselect an appliance.
// ==================================================

class ComponentSelectionPage extends StatefulWidget {
  final String buildingType;
  const ComponentSelectionPage({super.key, required this.buildingType});

  @override
  State<ComponentSelectionPage> createState() => _ComponentSelectionPageState();
}

class _ComponentSelectionPageState extends State<ComponentSelectionPage> {
  late final List<ApplianceType> appliances;

  @override
  void initState() {
    super.initState();
    appliances = _getAppliancesForBuilding(widget.buildingType);
  }

  List<ApplianceType> _getAppliancesForBuilding(String buildingType) {
    switch (buildingType.toLowerCase()) {
      // HOUSE APPLIANCES
      case 'house':
        return [
          ApplianceType(name: 'LED Bulb', watts: 10, icon: Icons.lightbulb),
          ApplianceType(name: 'Tube Light', watts: 40, icon: Icons.light),
          ApplianceType(name: 'Ceiling Fan', watts: 75, icon: Icons.air),
          ApplianceType(name: 'Television', watts: 100, icon: Icons.tv),
          ApplianceType(name: 'Refrigerator', watts: 200, icon: Icons.kitchen),
          ApplianceType(
            name: 'Air Conditioner',
            watts: 1500,
            icon: Icons.ac_unit,
          ),
          ApplianceType(
            name: 'Washing Machine',
            watts: 500,
            icon: Icons.local_laundry_service,
          ),
          ApplianceType(name: 'Laptop', watts: 65, icon: Icons.laptop),
          ApplianceType(name: 'Water Heater', watts: 2000, icon: Icons.shower),
          ApplianceType(name: 'Water Pump', watts: 750, icon: Icons.plumbing),
          ApplianceType(
            name: 'Microwave Oven',
            watts: 1200,
            icon: Icons.microwave,
          ),
          ApplianceType(name: 'Electric Iron', watts: 1000, icon: Icons.iron),
        ];

      // SHOP APPLIANCES
      case 'shop':
        return [
          ApplianceType(name: 'LED Bulb', watts: 10, icon: Icons.lightbulb),
          ApplianceType(name: 'Tube Light', watts: 40, icon: Icons.light),
          ApplianceType(name: 'Ceiling Fan', watts: 75, icon: Icons.air),
          ApplianceType(
            name: 'Air Conditioner',
            watts: 1500,
            icon: Icons.ac_unit,
          ),
          ApplianceType(
            name: 'Display Refrigerator',
            watts: 400,
            icon: Icons.kitchen,
          ),
          ApplianceType(
            name: 'Computer',
            watts: 150,
            icon: Icons.desktop_windows,
          ),
          ApplianceType(name: 'Laptop', watts: 65, icon: Icons.laptop),
          ApplianceType(
            name: 'Billing Machine',
            watts: 100,
            icon: Icons.point_of_sale,
          ),
          ApplianceType(
            name: 'Barcode Scanner',
            watts: 10,
            icon: Icons.qr_code_scanner,
          ),
          ApplianceType(name: 'Printer', watts: 50, icon: Icons.print),
          ApplianceType(name: 'CCTV Camera', watts: 20, icon: Icons.camera_alt),
          ApplianceType(name: 'Digital Signboard', watts: 100, icon: Icons.tv),
          ApplianceType(name: 'Water Pump', watts: 750, icon: Icons.plumbing),
        ];

      // COLLEGE / INSTITUTE APPLIANCES
      case 'college / institute':
      case 'college':
      case 'institute':
        return [
          ApplianceType(name: 'LED Bulb', watts: 10, icon: Icons.lightbulb),
          ApplianceType(name: 'Tube Light', watts: 40, icon: Icons.light),
          ApplianceType(name: 'Ceiling Fan', watts: 75, icon: Icons.air),
          ApplianceType(
            name: 'Air Conditioner',
            watts: 1500,
            icon: Icons.ac_unit,
          ),
          ApplianceType(
            name: 'Desktop Computer',
            watts: 150,
            icon: Icons.desktop_windows,
          ),
          ApplianceType(name: 'Laptop', watts: 65, icon: Icons.laptop),
          ApplianceType(
            name: 'Projector',
            watts: 300,
            icon: Icons.video_camera_back,
          ),
          ApplianceType(name: 'Smart Board', watts: 200, icon: Icons.tv),
          ApplianceType(name: 'Printer', watts: 50, icon: Icons.print),
          ApplianceType(name: 'Photocopier', watts: 1500, icon: Icons.copy),
          ApplianceType(name: 'Server', watts: 500, icon: Icons.dns),
          ApplianceType(name: 'WiFi Router', watts: 15, icon: Icons.wifi),
          ApplianceType(name: 'CCTV Camera', watts: 20, icon: Icons.camera_alt),
          ApplianceType(
            name: 'Water Cooler',
            watts: 500,
            icon: Icons.water_drop,
          ),
          ApplianceType(name: 'Water Pump', watts: 750, icon: Icons.plumbing),
          ApplianceType(
            name: 'Laboratory Equipment',
            watts: 1000,
            icon: Icons.science,
          ),
        ];

      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = appliances.where((a) => a.quantity > 0).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Appliance Selection')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: pageHeader(
              'Select Appliances',
              'Tap the appliances available in your ${widget.buildingType.toLowerCase()}.',
              Icons.electrical_services,
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1200
                    ? 6
                    : constraints.maxWidth >= 900
                    ? 5
                    : constraints.maxWidth >= 650
                    ? 4
                    : constraints.maxWidth >= 480
                    ? 3
                    : 2;
                return GridView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: appliances.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final item = appliances[index];
                    final selected = item.quantity > 0;
                    final accent =
                        applianceColors[index % applianceColors.length];
                    return Material(
                      color: selected
                          ? accent.withValues(alpha: 0.10)
                          : cardWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: selected ? accent : const Color(0xFFD8E3DE),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () =>
                            setState(() => item.setQuantity(selected ? 0 : 1)),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      radius: 24,
                                      backgroundColor: selected
                                          ? accent
                                          : accent.withValues(alpha: 0.14),
                                      child: Icon(
                                        item.icon,
                                        color: selected ? Colors.white : accent,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.name,
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: headingBlack,
                                        fontSize: 15,
                                        height: 1.15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${item.watts} W',
                                      style: const TextStyle(
                                        color: Color(0xFF5B6B66),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Icon(
                                selected
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                color: selected
                                    ? accent
                                    : const Color(0xFFB5C4BE),
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFD8E3DE))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$selectedCount',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                        ),
                      ),
                      const Text(
                        'selected',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5B6B66),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: selectedCount > 0
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => QuantitySelectionPage(
                                  buildingType: widget.buildingType,
                                  appliances: appliances
                                      .where((a) => a.quantity > 0)
                                      .toList(),
                                ),
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('CONTINUE'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// PAGE 4: QUANTITY SELECTION
// Pick the number of units with quick number chips.
// ==================================================

class QuantitySelectionPage extends StatefulWidget {
  final String buildingType;
  final List<ApplianceType> appliances;
  const QuantitySelectionPage({
    super.key,
    required this.buildingType,
    required this.appliances,
  });

  @override
  State<QuantitySelectionPage> createState() => _QuantitySelectionPageState();
}

class _QuantitySelectionPageState extends State<QuantitySelectionPage> {
  static const List<int> quickCounts = [1, 2, 3, 4, 5, 6, 7, 8];

  Future<void> _askQuantity(ApplianceType item) async {
    final controller = TextEditingController(text: item.quantity.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${item.name} quantity'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Number of units (1 - 30)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (value != null && value >= 1 && value <= 30) {
      setState(() => item.setQuantity(value));
    } else if (value != null && mounted) {
      showMessage(context, 'Enter a number between 1 and 30');
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalUnits = widget.appliances.fold<int>(
      0,
      (sum, a) => sum + a.quantity,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Appliance Quantity')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: pageHeader(
              'Set Quantity',
              'Choose how many units of each appliance you have.',
              Icons.format_list_numbered,
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                  itemCount: widget.appliances.length,
                  itemBuilder: (context, index) {
                    final item = widget.appliances[index];
                    final accent =
                        applianceColors[index % applianceColors.length];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFD8E3DE)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: accent.withValues(alpha: 0.14),
                                child: Icon(item.icon, color: accent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: headingBlack,
                                      ),
                                    ),
                                    Text(
                                      '${item.watts} W each',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF5B6B66),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryTint,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${item.quantity} unit${item.quantity == 1 ? '' : 's'}',
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'How many do you have?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF5B6B66),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ...quickCounts.map((n) {
                                final isSel = item.quantity == n;
                                return ChoiceChip(
                                  label: Text('$n'),
                                  selected: isSel,
                                  showCheckmark: false,
                                  selectedColor: accent,
                                  backgroundColor: Colors.white,
                                  side: BorderSide(
                                    color: isSel
                                        ? accent
                                        : const Color(0xFFBFD3CB),
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSel ? Colors.white : textGrey,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => item.setQuantity(n)),
                                );
                              }),
                              ChoiceChip(
                                label: Text(
                                  item.quantity > 8
                                      ? '${item.quantity}'
                                      : 'Other',
                                ),
                                selected: item.quantity > 8,
                                showCheckmark: false,
                                selectedColor: accent,
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                  color: item.quantity > 8
                                      ? accent
                                      : const Color(0xFFBFD3CB),
                                ),
                                labelStyle: TextStyle(
                                  color: item.quantity > 8
                                      ? Colors.white
                                      : textGrey,
                                  fontWeight: FontWeight.w800,
                                ),
                                onSelected: (_) => _askQuantity(item),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFD8E3DE))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$totalUnits',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                        ),
                      ),
                      const Text(
                        'total units',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5B6B66),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: totalUnits > 0
                          ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ApplianceMonitoringPage(
                                  buildingType: widget.buildingType,
                                  appliances: widget.appliances
                                      .where((a) => a.quantity > 0)
                                      .toList(),
                                ),
                              ),
                            )
                          : null,
                      icon: const Icon(Icons.power_settings_new),
                      label: const Text('START MONITORING'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// PAGE 5: INDIVIDUAL APPLIANCE MONITORING
// Every physical unit is a box. Tap a box to turn it ON / OFF.
// ==================================================

class ApplianceMonitoringPage extends StatefulWidget {
  final String buildingType;
  final List<ApplianceType> appliances;
  const ApplianceMonitoringPage({
    super.key,
    required this.buildingType,
    required this.appliances,
  });

  @override
  State<ApplianceMonitoringPage> createState() =>
      _ApplianceMonitoringPageState();
}

class _ApplianceMonitoringPageState extends State<ApplianceMonitoringPage> {
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Widget _unitBox(ApplianceType appliance, ApplianceUnit unit, double width) {
    final on = unit.isOn;
    return SizedBox(
      width: width,
      child: Material(
        color: on ? lightGreen : cardWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: on ? green : const Color(0xFFD8E3DE),
            width: on ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            setState(() {
              if (unit.isOn) {
                unit.turnOff();
              } else {
                unit.turnOn();
              }
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: on ? green : lightGrey,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.power_settings_new,
                        color: on ? Colors.white : const Color(0xFF5B6B66),
                        size: 22,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: on ? green : const Color(0xFFB5C4BE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        on ? 'ON' : 'OFF',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${appliance.name} ${unit.number}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: headingBlack,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  unit.durationLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: on ? green : textGrey,
                  ),
                ),
                const Text(
                  'Total ON time',
                  style: TextStyle(fontSize: 11, color: Color(0xFF5B6B66)),
                ),
                const SizedBox(height: 6),
                Text(
                  'ON: ${unit.startTimes.isEmpty ? "--" : unit.formatTime(unit.startTimes.last)}',
                  style: const TextStyle(fontSize: 11, color: textGrey),
                ),
                Text(
                  'OFF: ${unit.stopTimes.isEmpty ? "--" : unit.formatTime(unit.stopTimes.last)}',
                  style: const TextStyle(fontSize: 11, color: textGrey),
                ),
                const SizedBox(height: 6),
                Text(
                  on ? 'Tap to turn OFF' : 'Tap to turn ON',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: on ? coral : primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allUnits = widget.appliances.fold<int>(
      0,
      (sum, a) => sum + a.quantity,
    );
    final running = widget.appliances.fold<int>(
      0,
      (sum, a) => sum + a.activeUnits,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Appliance Monitoring')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: pageHeader(
              'Live Monitoring',
              'Tap a box to turn that unit ON or OFF. Each unit keeps its own timer.',
              Icons.power,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: _monitorSummary(
                    'Total units',
                    '$allUnits',
                    primaryColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _monitorSummary('Currently ON', '$running', green),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: List.generate(widget.appliances.length, (index) {
                final appliance = widget.appliances[index];
                final accent = applianceColors[index % applianceColors.length];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD8E3DE)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: accent.withValues(alpha: 0.14),
                            child: Icon(appliance.icon, color: accent),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appliance.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: headingBlack,
                                  ),
                                ),
                                Text(
                                  '${appliance.watts} W each',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF5B6B66),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: appliance.activeUnits > 0
                                  ? lightGreen
                                  : lightGrey,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${appliance.activeUnits} of ${appliance.quantity} ON',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: appliance.activeUnits > 0
                                    ? green
                                    : textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, c) {
                          const spacing = 10.0;
                          final cols = (c.maxWidth / 165)
                              .floor()
                              .clamp(2, 6)
                              .toInt();
                          final boxWidth =
                              ((c.maxWidth - spacing * (cols - 1)) / cols)
                                  .floorToDouble();
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: appliance.units
                                .map((u) => _unitBox(appliance, u, boxWidth))
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFD8E3DE))),
            ),
            child: SafeArea(
              top: false,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EnergyCalculationPage(
                      buildingType: widget.buildingType,
                      appliances: widget.appliances,
                    ),
                  ),
                ),
                icon: const Icon(Icons.analytics),
                label: const Text('VIEW ENERGY MONITORING'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _monitorSummary(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: const TextStyle(color: textGrey)),
        ],
      ),
    );
  }
}

// ==================================================
// PAGE 6: ENERGY CALCULATION, APPLIANCE BREAKDOWN AND GRAPH
// ==================================================

class EnergyCalculationPage extends StatefulWidget {
  final String buildingType;
  final List<ApplianceType> appliances;
  const EnergyCalculationPage({
    super.key,
    required this.buildingType,
    required this.appliances,
  });

  @override
  State<EnergyCalculationPage> createState() => _EnergyCalculationPageState();
}

class _EnergyCalculationPageState extends State<EnergyCalculationPage> {
  Timer? refreshTimer;
  final rateController = TextEditingController(text: '7');
  double rate = 7;
  int? selectedBarIndex;

  // Typical effective running hours per day, used for the weekly / monthly
  // forecast. The user can change them on the report page.
  static const Map<String, double> _defaultDailyHours = {
    'LED Bulb': 6,
    'Tube Light': 6,
    'Ceiling Fan': 8,
    'Television': 4,
    'Refrigerator': 8, // compressor cycles on and off
    'Air Conditioner': 6,
    'Washing Machine': 1,
    'Laptop': 6,
    'Computer': 6,
    'Water Heater': 1,
    'Water Pump': 1,
    'Microwave Oven': 0.5,
    'Electric Iron': 0.5,
    'Printer': 0.5,
  };

  late final Map<ApplianceType, double> dailyHours;

  @override
  void initState() {
    super.initState();
    dailyHours = {
      for (final a in widget.appliances) a: _defaultDailyHours[a.name] ?? 4,
    };
    refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.appliances.any((a) => a.activeUnits > 0))
        setState(() {});
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    rateController.dispose();
    super.dispose();
  }

  double get totalKwh =>
      widget.appliances.fold(0.0, (sum, a) => sum + a.energyKwh);
  int get totalUnits => widget.appliances.fold(0, (sum, a) => sum + a.quantity);
  int get activeUnits =>
      widget.appliances.fold(0, (sum, a) => sum + a.activeUnits);
  double get totalLoad =>
      widget.appliances.fold(0.0, (sum, a) => sum + a.connectedWatts);

  // kWh per day for one appliance type = watts x units x hours per day / 1000
  double applianceDailyKwh(ApplianceType a) =>
      a.watts * a.quantity * (dailyHours[a] ?? 0) / 1000.0;

  double get dailyKwh =>
      widget.appliances.fold(0.0, (sum, a) => sum + applianceDailyKwh(a));

  Widget _periodRow(
    String label,
    String days,
    double kwh, {
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: highlight ? primaryTint : Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFDDE8E3))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: headingBlack,
                  ),
                ),
                Text(
                  days,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF5B6B66),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '${kwh.toStringAsFixed(2)} kWh',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: headingBlack,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              '₹${(kwh * rate).toStringAsFixed(2)}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hoursRow(ApplianceType a, int index) {
    final accent = applianceColors[index % applianceColors.length];
    final hours = dailyHours[a] ?? 0;
    final dayKwh = applianceDailyKwh(a);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD8E3DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: accent.withValues(alpha: 0.14),
                child: Icon(a.icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: headingBlack,
                      ),
                    ),
                    Text(
                      '${a.quantity} × ${a.watts} W',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF5B6B66),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                color: accent,
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: hours > 0
                    ? () => setState(
                        () => dailyHours[a] = (hours - 0.5)
                            .clamp(0.0, 24.0)
                            .toDouble(),
                      )
                    : null,
              ),
              SizedBox(
                width: 54,
                child: Text(
                  '${hours.toStringAsFixed(1)} h',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: headingBlack,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                color: accent,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: hours < 24
                    ? () => setState(
                        () => dailyHours[a] = (hours + 0.5)
                            .clamp(0.0, 24.0)
                            .toDouble(),
                      )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Week: ${(dayKwh * 7).toStringAsFixed(2)} kWh • ₹${(dayKwh * 7 * rate).toStringAsFixed(2)}\n'
            'Month: ${(dayKwh * 30).toStringAsFixed(2)} kWh • ₹${(dayKwh * 30 * rate).toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: textGrey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...widget.appliances]
      ..sort((a, b) => b.energyKwh.compareTo(a.energyKwh));
    final maxEnergy = sorted.fold<double>(
      0,
      (m, a) => a.energyKwh > m ? a.energyKwh : m,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Energy Monitoring')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.smart_toy_outlined),
        label: const Text('Energy AI Chat'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EnergyChatbotPage(
              buildingType: widget.buildingType,
              appliances: widget.appliances,
              rate: rate,
            ),
          ),
        ),
      ),
      body: Container(
        color: pageBackground,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            pageHeader(
              'Energy Usage Report',
              'Recorded energy for ${widget.buildingType}. Energy = Power (kW) × recorded ON time (hours).',
              Icons.analytics,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _metric(
                  'Recorded energy',
                  '${totalKwh.toStringAsFixed(4)} kWh',
                  primaryColor,
                ),
                _metric('Selected units', '$totalUnits', purple),
                _metric('Currently ON', '$activeUnits', green),
                _metric(
                  'Active load',
                  '${totalLoad.toStringAsFixed(0)} W',
                  orange,
                ),
                _metric(
                  'Est. monthly usage',
                  '${(dailyKwh * 30).toStringAsFixed(1)} kWh',
                  const Color(0xFF0E7490),
                ),
                _metric(
                  'Est. monthly bill',
                  '₹${(dailyKwh * 30 * rate).toStringAsFixed(0)}',
                  coral,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Appliance-wise energy consumption',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: headingBlack,
              ),
            ),
            const SizedBox(height: 10),
            ...sorted.map((a) {
              final fraction = maxEnergy <= 0 ? 0.0 : a.energyKwh / maxEnergy;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              a.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF171717),
                              ),
                            ),
                          ),
                          Text(
                            '${a.energyKwh.toStringAsFixed(4)} kWh',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF171717),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 24,
                          backgroundColor: lightGrey,
                          color:
                              applianceColors[widget.appliances.indexOf(a) %
                                  applianceColors.length],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${a.quantity} unit(s) • ${a.totalHours.toStringAsFixed(2)} total ON hours',
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF242424),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 18),
            const Text(
              'Energy consumption graph',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: headingBlack,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDDE8E3)),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.07),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tap a bar to view appliance usage',
                    style: TextStyle(
                      color: textGrey,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (selectedBarIndex != null &&
                      selectedBarIndex! < sorted.length)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color:
                            chartColors[selectedBarIndex! % chartColors.length]
                                .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${sorted[selectedBarIndex!].name}: ${sorted[selectedBarIndex!].energyKwh.toStringAsFixed(4)} kWh',
                        style: TextStyle(
                          color:
                              chartColors[selectedBarIndex! %
                                  chartColors.length],
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  SizedBox(
                    height: 340,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(sorted.length, (index) {
                          final appliance = sorted[index];
                          final fraction = maxEnergy <= 0
                              ? 0.0
                              : appliance.energyKwh / maxEnergy;
                          final barColor =
                              chartColors[index % chartColors.length];
                          final isSelected = selectedBarIndex == index;
                          return GestureDetector(
                            onTap: () => setState(() {
                              selectedBarIndex = selectedBarIndex == index
                                  ? null
                                  : index;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 132,
                              margin: const EdgeInsets.symmetric(horizontal: 7),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? barColor.withValues(alpha: 0.10)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? barColor
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    appliance.energyKwh.toStringAsFixed(2),
                                    style: TextStyle(
                                      color: barColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),
                                        width: 66,
                                        height: fraction == 0
                                            ? 6
                                            : (fraction * 300).clamp(
                                                6.0,
                                                300.0,
                                              ),
                                        decoration: BoxDecoration(
                                          color: barColor,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(8),
                                              ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: barColor.withValues(
                                                alpha: 0.25,
                                              ),
                                              blurRadius: 7,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    appliance.name,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: const Color(0xFF171717),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Energy values are shown in kWh. Scroll horizontally to see all appliances.',
                    style: TextStyle(
                      color: Color(0xFF202020),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Estimated electricity cost',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: headingBlack,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: rateController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Electricity rate (₹ per kWh)',
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              onChanged: (value) =>
                  setState(() => rate = double.tryParse(value) ?? 0),
            ),
            const SizedBox(height: 10),
            _metric(
              'Cost for recorded usage',
              '₹${(totalKwh * rate).toStringAsFixed(2)}',
              green,
            ),
            const SizedBox(height: 8),
            const Text(
              'Note: The cost above is calculated only from the ON time recorded in this app session. See the weekly and monthly forecast below for longer periods.',
              style: TextStyle(fontSize: 12, color: textGrey),
            ),
            const SizedBox(height: 22),
            const Text(
              'Weekly and monthly usage & bill',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: headingBlack,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Forecast based on how many hours per day each appliance runs. Change the hours below and the usage and bill update. Week = 7 days, month = 30 days, at your electricity rate.',
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: Color(0xFF5B6B66),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDDE8E3)),
              ),
              child: Column(
                children: [
                  Container(
                    color: primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Period',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Usage',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Bill',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _periodRow('Per day', '1 day', dailyKwh),
                  _periodRow('Per week', '7 days', dailyKwh * 7),
                  _periodRow(
                    'Per month',
                    '30 days',
                    dailyKwh * 30,
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Daily running hours',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: headingBlack,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => setState(() {
                    for (final a in widget.appliances) {
                      dailyHours[a] = _defaultDailyHours[a.name] ?? 4;
                    }
                  }),
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...List.generate(
              widget.appliances.length,
              (i) => _hoursRow(widget.appliances[i], i),
            ),
            const Text(
              'Tip: Refrigerators, air conditioners and heaters switch on and off by themselves, so enter the hours they actually draw power, not the full 24 hours.',
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Color(0xFF5B6B66),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EnergyRecommendationsPage(
                    appliances: widget.appliances,
                    buildingType: widget.buildingType,
                    rate: rate,
                  ),
                ),
              ),
              icon: const Icon(Icons.lightbulb),
              label: const Text('VIEW ENERGY-SAVING RECOMMENDATIONS'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF242424),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================
// GEMINI AI ENERGY CHATBOT
// Calls a Supabase Edge Function. The Gemini API key stays on the server.
// ==================================================

class _ChatMessage {
  final String role;
  final String text;
  const _ChatMessage(this.role, this.text);
}

class EnergyChatbotPage extends StatefulWidget {
  final String buildingType;
  final List<ApplianceType> appliances;
  final double rate; // Rs per kWh entered by the user
  const EnergyChatbotPage({
    super.key,
    required this.buildingType,
    required this.appliances,
    this.rate = 7,
  });

  @override
  State<EnergyChatbotPage> createState() => _EnergyChatbotPageState();
}

class _EnergyChatbotPageState extends State<EnergyChatbotPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final List<_ChatMessage> messages = [
    const _ChatMessage(
      'model',
      'Hello! I am your Energy Assistant. Ask me about your appliance usage, electricity cost, or ways to save energy. You can ask in English or Kannada.',
    ),
  ];
  bool sending = false;

  Map<String, dynamic> get energyContext {
    final total = widget.appliances.fold<double>(
      0,
      (sum, item) => sum + item.energyKwh,
    );
    final running = widget.appliances.fold<int>(
      0,
      (sum, item) => sum + item.activeUnits,
    );
    final double ratePerKwh = widget.rate;
    final totalUnits = widget.appliances.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final sorted = [...widget.appliances]
      ..sort((a, b) => b.energyKwh.compareTo(a.energyKwh));

    final appliances = widget.appliances.map((item) {
      final share = total <= 0 ? 0.0 : item.energyKwh / total * 100;
      return {
        'name': item.name,
        'ratedPowerWatts': item.watts,
        'quantity': item.quantity,
        'unitsCurrentlyOn': item.activeUnits,
        'currentLoadWatts': item.connectedWatts,
        'recordedOnHours': double.parse(item.totalHours.toStringAsFixed(3)),
        'recordedEnergyKwh': double.parse(item.energyKwh.toStringAsFixed(4)),
        'percentOfTotalEnergy': double.parse(share.toStringAsFixed(1)),
        'estimatedCostRupees': double.parse(
          (item.energyKwh * ratePerKwh).toStringAsFixed(2),
        ),
        'units': item.units
            .map(
              (u) => {
                'unitNumber': u.number,
                'isOn': u.isOn,
                'totalOnTime': u.durationLabel,
                'lastOnTime': u.startTimes.isEmpty
                    ? null
                    : u.formatTime(u.startTimes.last),
                'lastOffTime': u.stopTimes.isEmpty
                    ? null
                    : u.formatTime(u.stopTimes.last),
              },
            )
            .toList(),
      };
    }).toList();

    return {
      'buildingType': widget.buildingType,
      'ratePerKwhRupees': ratePerKwh,
      'totalRecordedEnergyKwh': double.parse(total.toStringAsFixed(4)),
      'totalEstimatedCostRupees': double.parse(
        (total * ratePerKwh).toStringAsFixed(2),
      ),
      'totalUnits': totalUnits,
      'unitsCurrentlyOn': running,
      'currentActiveLoadWatts': widget.appliances.fold<double>(
        0,
        (sum, item) => sum + item.connectedWatts,
      ),
      'highestConsumer': sorted.isEmpty ? null : sorted.first.name,
      'appliances': appliances,
    };
  }

  Future<void> sendMessage([String? suggested]) async {
    final question = (suggested ?? messageController.text).trim();
    if (question.isEmpty || sending) return;

    setState(() {
      messages.add(_ChatMessage('user', question));
      messageController.clear();
      sending = true;
    });
    _scrollToBottom();

    try {
      final history = messages
          .where((m) => m.role == 'user' || m.role == 'model')
          .toList();
      // Send the recent conversation, excluding the latest question because
      // it is supplied separately as `message`.
      final prior = history.length > 1
          ? history.sublist(0, history.length - 1)
          : <_ChatMessage>[];
      final response = await Supabase.instance.client.functions.invoke(
        'dynamic-task',
        body: {
          'message': question,
          'history': prior
              .take(10)
              .map((m) => {'role': m.role, 'text': m.text})
              .toList(),
          'energyContext': energyContext,
        },
      );

      final data = response.data;
      final reply = data is Map ? data['reply']?.toString() : null;
      if (reply == null || reply.trim().isEmpty) {
        throw Exception('The AI service returned an empty response.');
      }
      if (!mounted) return;
      setState(() => messages.add(_ChatMessage('model', reply.trim())));
    } on FunctionException catch (e) {
      if (!mounted) return;
      final details =
          e.details?.toString() ?? e.reasonPhrase ?? 'Please try again.';
      setState(
        () => messages.add(
          _ChatMessage(
            'model',
            'I could not connect to the AI service. $details',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(
        () => messages.add(
          _ChatMessage(
            'model',
            'Something went wrong while contacting the Energy Assistant. Check your internet connection and Supabase function setup, then try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => sending = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      'Which appliance uses the most energy?',
      'How can I reduce my electricity bill?',
      'ನನ್ನ ವಿದ್ಯುತ್ ಬಳಕೆಯನ್ನು ಹೇಗೆ ಕಡಿಮೆ ಮಾಡಬಹುದು?',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Energy AI Assistant'),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            icon: const Icon(Icons.delete_outline),
            onPressed: sending
                ? null
                : () => setState(() {
                    messages
                      ..clear()
                      ..add(
                        const _ChatMessage(
                          'model',
                          'Chat cleared. How can I help you understand your energy usage?',
                        ),
                      );
                  }),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: primaryTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFCBE3DA)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: primaryColor,
                        child: Icon(
                          Icons.smart_toy,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your personal energy guide',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: headingBlack,
                              ),
                            ),
                            Text(
                              '${widget.buildingType} • ${widget.appliances.length} appliance types • ${energyContext['totalRecordedEnergyKwh']} kWh recorded',
                              style: const TextStyle(
                                fontSize: 13,
                                color: textGrey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (messages.length == 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: suggestions
                          .map(
                            (q) => ActionChip(
                              label: Text(
                                q,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFBFD3CB)),
                              onPressed: sending ? null : () => sendMessage(q),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                    itemCount: messages.length + (sending ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: lightGrey),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Thinking...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final item = messages[index];
                      final isUser = item.role == 'user';
                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isUser ? primaryColor : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isUser ? 16 : 4),
                              bottomRight: Radius.circular(isUser ? 4 : 16),
                            ),
                            border: isUser
                                ? null
                                : Border.all(color: const Color(0xFFD8E3DE)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: SelectableText.rich(
                            formatAiReply(
                              item.text,
                              TextStyle(
                                color: isUser
                                    ? Colors.white
                                    : const Color(0xFF1F2933),
                                fontSize: 15,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFD8E3DE))),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: messageController,
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => sendMessage(),
                          decoration: const InputDecoration(
                            hintText: 'Ask about your energy usage...',
                            prefixIcon: Icon(Icons.chat_bubble_outline),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 54,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: sending ? null : () => sendMessage(),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// PAGE 7: BILINGUAL ENERGY-SAVING RECOMMENDATIONS
// ==================================================

class EnergyRecommendationsPage extends StatelessWidget {
  final List<ApplianceType> appliances;
  final String buildingType;
  final double rate;
  const EnergyRecommendationsPage({
    super.key,
    required this.appliances,
    this.buildingType = 'your building',
    this.rate = 7,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = [...appliances]
      ..sort((a, b) => b.energyKwh.compareTo(a.energyKwh));
    final highest = sorted.isEmpty ? null : sorted.first;
    final tips = <List<String>>[
      [
        'Switch off lights and fans when rooms are empty.',
        'ಕೊಠಡಿಯಲ್ಲಿ ಯಾರೂ ಇಲ್ಲದಾಗ ದೀಪಗಳು ಮತ್ತು ಫ್ಯಾನ್‌ಗಳನ್ನು ಆಫ್ ಮಾಡಿ.',
      ],
      [
        'Use LED bulbs instead of conventional high-power bulbs.',
        'ಹೆಚ್ಚು ವಿದ್ಯುತ್ ಬಳಸುವ ಸಾಮಾನ್ಯ ಬಲ್ಬ್‌ಗಳ ಬದಲು ಎಲ್‌ಇಡಿ ಬಲ್ಬ್‌ಗಳನ್ನು ಬಳಸಿ.',
      ],
      [
        'Avoid keeping devices on standby for long periods.',
        'ಉಪಕರಣಗಳನ್ನು ದೀರ್ಘಕಾಲ ಸ್ಟ್ಯಾಂಡ್‌ಬೈ ಸ್ಥಿತಿಯಲ್ಲಿ ಇಡಬೇಡಿ.',
      ],
      [
        'Use air conditioners at a moderate temperature and clean their filters regularly.',
        'ಏರ್ ಕಂಡೀಷನರ್ ಅನ್ನು ಮಧ್ಯಮ ತಾಪಮಾನದಲ್ಲಿ ಬಳಸಿ ಮತ್ತು ಫಿಲ್ಟರ್‌ಗಳನ್ನು ನಿಯಮಿತವಾಗಿ ಸ್ವಚ್ಛಗೊಳಿಸಿ.',
      ],
      [
        'Run washing machines with full loads whenever practical.',
        'ಸಾಧ್ಯವಾದಾಗ ವಾಷಿಂಗ್ ಮಷೀನ್ ಅನ್ನು ಪೂರ್ಣ ಲೋಡ್‌ನೊಂದಿಗೆ ಚಲಾಯಿಸಿ.',
      ],
      [
        'Switch off the water heater after the required hot water is available.',
        'ಅಗತ್ಯವಾದ ಬಿಸಿ ನೀರು ದೊರೆತ ನಂತರ ವಾಟರ್ ಹೀಟರ್ ಅನ್ನು ಆಫ್ ಮಾಡಿ.',
      ],
      [
        'Maintain refrigerators and avoid opening their doors frequently.',
        'ರೆಫ್ರಿಜರೇಟರ್ ಅನ್ನು ಸರಿಯಾಗಿ ನಿರ್ವಹಿಸಿ ಮತ್ತು ಬಾಗಿಲನ್ನು ಪದೇಪದೇ ತೆರೆಯಬೇಡಿ.',
      ],
      [
        'Use appliances during suitable hours and avoid unnecessary operation.',
        'ಅಗತ್ಯವಿರುವ ಸಮಯದಲ್ಲೇ ಉಪಕರಣಗಳನ್ನು ಬಳಸಿ ಮತ್ತು ಅನಗತ್ಯ ಬಳಕೆಯನ್ನು ತಪ್ಪಿಸಿ.',
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Energy-Saving Recommendations')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          pageHeader(
            'Save Energy, Save Money',
            'Personalised suggestions based on the energy recorded for your appliances.',
            Icons.eco,
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EnergyChatbotPage(
                  buildingType: buildingType,
                  appliances: appliances,
                  rate: rate,
                ),
              ),
            ),
            icon: const Icon(Icons.smart_toy_outlined),
            label: const Text('ASK ENERGY AI ASSISTANT'),
          ),
          const SizedBox(height: 8),
          if (highest != null)
            Card(
              color: primaryTint,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Highest recorded energy consumer',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: headingBlack,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      highest.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    Text(
                      '${highest.energyKwh.toStringAsFixed(4)} kWh recorded',
                      style: const TextStyle(color: textGrey),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Review its operating time and switch it off whenever it is not required.',
                      style: TextStyle(color: textGrey),
                    ),
                    const Text(
                      'ಅಗತ್ಯವಿಲ್ಲದಾಗ ಈ ಉಪಕರಣವನ್ನು ಆಫ್ ಮಾಡಿ ಮತ್ತು ಅದರ ಬಳಕೆಯ ಸಮಯವನ್ನು ಪರಿಶೀಲಿಸಿ.',
                      style: TextStyle(color: textGrey),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          ...tips.map(
            (tip) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, color: green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tip[0],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(left: 34),
                      child: Text(
                        tip[1],
                        style: const TextStyle(color: darkTeal),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            icon: const Icon(Icons.home),
            label: const Text('BACK TO HOME'),
          ),
        ],
      ),
    );
  }
}
