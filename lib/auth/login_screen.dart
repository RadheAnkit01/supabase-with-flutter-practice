import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_with_flutter/auth/register_screen.dart';
import 'package:supabase_with_flutter/home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool isGoogleLoading = false;
  final supabase = Supabase.instance.client;

  void login() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await supabase.auth.signInWithPassword(
        password: passwordController.text,
        email: emailController.text,
      );
      if (response.user != null && response.session != null) {
        // Navigate to home screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (context) => false,
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> continueWithGoogle() async {
    if (isGoogleLoading) return;

    setState(() {
      isGoogleLoading = true;
    });

    try {
      const scopes = ['email', 'profile'];

      // 1. Authenticate with Google
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();

      // 2. Get Google ID Token
      final idToken = account.authentication.idToken;

      if (idToken == null) {
        throw Exception('Google ID Token not found.');
      }

      // 3. Get Google Access Token
      final authorization =
          await account.authorizationClient.authorizationForScopes(scopes) ??
          await account.authorizationClient.authorizeScopes(scopes);

      final accessToken = authorization.accessToken;

      if (accessToken.isEmpty) {
        throw Exception('Google Access Token not found.');
      }

      // 4. Authenticate with Supabase
      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      // 5. Navigate after successful authentication
      if (response.user != null && response.session != null) {
        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Google Sign-In Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Google Sign-In failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          isGoogleLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Screen')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: isLoading ? null : login,
            child: isLoading
                ? const CircularProgressIndicator(
                    color: Colors.black,
                    padding: EdgeInsets.all(8),
                  )
                : const Text('Login'),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              debugPrint("continue google tapped");
              isGoogleLoading ? null : continueWithGoogle();
            },

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/icons/google.png', width: 30, height: 30),
                const SizedBox(width: 12),
                isGoogleLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text('Sign in with Google'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegisterScreen()),
              );
            },
            child: Text("Don't have an account? Register "),
          ),
        ],
      ),
    );
  }
}
