import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';

// If you created firebase_options.dart via the FlutterFire CLI, import it.
// import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const TaanpuraApp());
}

// --- Simple AuthService using Firebase ---
class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? get user => _auth.currentUser;

  AuthService() {
    _auth.userChanges().listen((u) {
      notifyListeners();
    });
  }

  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

// --- App Entry ---
class TaanpuraApp extends StatelessWidget {
  const TaanpuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthService>(
      create: (_) => AuthService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Taanpura',
        theme: ThemeData(
          primarySwatch: Colors.deepOrange,
          fontFamily: 'SakalBharati',
          scaffoldBackgroundColor: const Color(0xFF2B0B0B), // dark maroon base
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/login': (_) => const LoginScreen(),
          '/signup': (_) => const SignupScreen(),
          '/home': (_) => const HomeScreen(),
          '/settings': (_) => const SettingsScreen(),
        },
      ),
    );
  }
}

// -------------------- Splash --------------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeIn);
    _anim.forward();

    // small delay then navigate depending on auth
    Future.delayed(const Duration(milliseconds: 1100), () {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: Container(
        color: const Color(0xFF2B0B0B),
        child: Center(
          child: Text('Taanpura',
              style: TextStyle(
                fontSize: 40,
                color: const Color.fromARGB(255, 212, 170, 64),
                fontFamily: 'SakalBharati',
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              )),
        ),
      ),
    );
  }
}

// -------------------- Login Screen --------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  Future<void> _doLogin() async {
    setState(() => _loading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).signIn(_email.text.trim(), _pass.text);
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = const Color.fromARGB(255, 212, 170, 64);
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: [
              Text('Welcome', style: TextStyle(fontSize: 30, color: gold, fontFamily: 'SakalBharati')),
              const SizedBox(height: 22),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _doLogin,
                child: _loading ? const CircularProgressIndicator() : const Text('Login'),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: const Text('Create account')),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------- Signup Screen --------------------
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;

  Future<void> _doSignup() async {
    setState(() => _loading = true);
    try {
      await Provider.of<AuthService>(context, listen: false).signUp(_email.text.trim(), _pass.text);
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign up failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = const Color.fromARGB(255, 212, 170, 64);
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Sign up')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            children: [
              Text('Create account', style: TextStyle(fontSize: 28, color: gold, fontFamily: 'SakalBharati')),
              const SizedBox(height: 16),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _loading ? null : _doSignup, child: _loading ? const CircularProgressIndicator() : const Text('Sign Up')),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------- Home (Taanpura) Screen --------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  String selectedPitch = 'C';
  String selectedString = 'Sa';

  final List<String> pitches = ['C', 'Csharp', 'D', 'Dsharp', 'E', 'F', 'Fsharp', 'G', 'Gsharp', 'A', 'Asharp', 'B'];
  final List<String> strings = ['Sa', 'Re', 'Ga', 'Ma', 'Pa', 'Dha', 'Ni'];

  late final AnimationController _anim;
  late final Animation<double> _titleFade;
  late final Animation<double> _panelFade;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _titleFade = CurvedAnimation(parent: _anim, curve: const Interval(0.0, 0.65, curve: Curves.easeIn));
    _panelFade = CurvedAnimation(parent: _anim, curve: const Interval(0.35, 1.0, curve: Curves.easeOut));
    _anim.forward();
  }

  Future<void> _play(String pitch) async {
    final fileName = 'audio/taanpura_$pitch.mp3';
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(fileName));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Play error: $e')));
    }
  }

  void _pause() => _player.pause();

  @override
  void dispose() {
    _anim.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gold = const Color.fromARGB(255, 212, 170, 64);
    final darkBG = const Color(0xFF2B0B0B); // maroon

    return Scaffold(
      appBar: AppBar(
        title: const Text('Taanpura Droid'),
        backgroundColor: darkBG,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            onPressed: () => Provider.of<AuthService>(context, listen: false).signOut().then((_) {
              Navigator.pushReplacementNamed(context, '/login');
            }),
            icon: const Icon(Icons.logout),
          ),
        ],
        elevation: 0,
      ),
      body: Stack(
        children: [
          // background image full-screen
          Positioned.fill(
            child: Image.asset(
              'assets/images/taanpura_image.png',
              fit: BoxFit.cover,
              alignment: Alignment.bottomLeft,
              colorBlendMode: BlendMode.darken,
              color: Colors.black.withOpacity(0.55),
            ),
          ),

          // glassy translucent panel at center
          Center(
            child: FadeTransition(
              opacity: _panelFade,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.86,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FadeTransition(
                      opacity: _titleFade,
                      child: Text('Taanpura', style: TextStyle(fontSize: 28, color: gold, fontFamily: 'SakalBharati', fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 14),

                    // String dropdown
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'First String',
                        labelStyle: TextStyle(color: gold),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color.fromRGBO(255,255,255,0.08))),
                      ),
                      dropdownColor: const Color(0xFF3A0F0F),
                      value: selectedString,
                      items: strings.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(color: Colors.white)))).toList(),
                      onChanged: (v) => setState(() => selectedString = v!),
                    ),
                    const SizedBox(height: 12),

                    // Pitch dropdown
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Pitch',
                        labelStyle: TextStyle(color: gold),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color.fromRGBO(255,255,255,0.08))),
                      ),
                      dropdownColor: const Color(0xFF3A0F0F),
                      value: selectedPitch,
                      items: pitches.map((p) => DropdownMenuItem(value: p, child: Text(p.replaceAll('sharp', '#'), style: const TextStyle(color: Colors.white)))).toList(),
                      onChanged: (v) => setState(() => selectedPitch = v!),
                    ),
                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _play(selectedPitch),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF5A1C1C), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                        ),
                        ElevatedButton.icon(
                          onPressed: _pause,
                          icon: const Icon(Icons.pause),
                          label: const Text('Pause'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF422222), padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------- Settings (simple) --------------------
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          children: [
            ListTile(title: const Text('User'), subtitle: Text(auth.user?.email ?? 'Not signed in')),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                // mock premium toggle — replace with real IAP later
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Premium unlocked (mock)')));
              },
              child: const Text('Buy Premium (mock)'),
            )
          ],
        ),
      ),
    );
  }
}
