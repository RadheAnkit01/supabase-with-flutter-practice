import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_with_flutter/home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool isGoogleLoading = false;

  final supabase = Supabase.instance.client;

  void register() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await supabase.auth.signUp(
        password: passwordController.text,
        email: emailController.text,
      );
      if (response.user != null && response.session != null) {
        // Navigate to home screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (context) => false,
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }

    setState(() {
      isLoading = false;
    });
  }

  // void continueWithGoogle() async {
  //   setState(() {
  //     isGoogleLoading = true;
  //   });

  //   try {
  //     GoogleSignIn signIn = GoogleSignIn.instance;
  //     await signIn.initialize(
  //       serverClientId: dotenv.get('WEB_CLIENT_ID'),
  //       clientId: Platform.isAndroid
  //           ? dotenv.get('ANDROID_CLIENT_ID')
  //           : dotenv.get('IOS_CLIENT_ID'),
  //     );
  //     GoogleSignInAccount account = await signIn.authenticate();
  //     String idToken = account.authentication.idToken ?? "";

  //     final authorization =
  //         await account.authorizationClient.authorizationForScopes([
  //           'email',
  //           'profile',
  //         ]) ??
  //         await account.authorizationClient.authorizeScopes([
  //           'email',
  //           'profile',
  //         ]);

  //     final response = await supabase.auth.signInWithIdToken(
  //       provider: OAuthProvider.google,
  //       idToken: idToken,
  //       accessToken: authorization.accessToken,
  //     );

  //     if (response.user != null && response.session != null) {
  //       // Navigate to home screen
  //       Navigator.pushAndRemoveUntil(
  //         context,
  //         MaterialPageRoute(builder: (context) => const HomeScreen()),
  //         (context) => false,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     ScaffoldMessenger.of(context)
  //         .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
  //   } finally {
  //     setState(() {
  //       isGoogleLoading = false;
  //     });
  //   }
  // }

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
      debugPrint('Google Sign-Up Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Google Sign-Up failed: $e')));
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
      appBar: AppBar(title: const Text('Register Screen')),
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
            onPressed: isLoading ? null : register,
            child: isLoading
                ? const CircularProgressIndicator(
                    color: Colors.black,
                    padding: EdgeInsets.all(8),
                  )
                : const Text('Register'),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () {
              isGoogleLoading ? null : continueWithGoogle();
            },

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/icons/google.png', width: 30, height: 30),
                const SizedBox(width: 12),
                isGoogleLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text('Sign Up with Google'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Already have an account? Login "),
          ),
        ],
      ),
    );
  }
}
