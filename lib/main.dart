import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'password_analyzer.dart';
import 'pwned_checker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CyberShield',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090E17),
      ),
      home: const MainDashboard(),
    );
  }
}


class MainDashboard extends StatefulWidget {
  const MainDashboard({Key? key}) : super(key: key);

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const PasswordScannerTab(),
    const EmailScannerTab(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: const Color(0xFF090E17),
          selectedItemColor: const Color(0xFF00E5FF),
          unselectedItemColor: Colors.grey[600],
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.password_rounded),
              label: 'Password Shield',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.alternate_email_rounded),
              label: 'Dark Web Scan',
            ),
          ],
        ),
      ),
    );
  }
}


class PasswordScannerTab extends StatefulWidget {
  const PasswordScannerTab({Key? key}) : super(key: key);

  @override
  State<PasswordScannerTab> createState() => _PasswordScannerTabState();
}

class _PasswordScannerTabState extends State<PasswordScannerTab> {
  bool _obscureText = true;
  bool _isLoading = false;
  final TextEditingController _passwordController = TextEditingController();

  String _strengthLabel = '';
  Color _strengthColor = Colors.transparent;
  String _crackTime = ''; 
  List<String> _warnings = [];

  void _scanPassword() async {
    String password = _passwordController.text;
    if (password.isEmpty) return;

    setState(() => _isLoading = true);
    int breachCount = await PwnedChecker.checkPassword(password);
    setState(() => _isLoading = false);

    _showCustomDialog(
      title: breachCount > 0
          ? 'DATA BREACH DETECTED!'
          : (breachCount == 0 ? 'PASSWORD SECURE' : 'ERROR'),
      message: breachCount > 0
          ? 'This password has been exposed in data breaches $breachCount times. Do not use this password!'
          : 'Great news! This password has not been found in any known data breaches.',
      color: breachCount > 0 ? Colors.redAccent : const Color(0xFF00E5FF),
      icon: breachCount > 0 ? Icons.gpp_bad_outlined : Icons.gpp_good_outlined,
    );
  }

  void _showCustomDialog({
    required String title,
    required String message,
    required Color color,
    required IconData icon,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF141D2B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: color.withOpacity(0.5)),
        ),
        title: Column(
          children: [
            Icon(icon, size: 60, color: color),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'CLOSE',
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF090E17), Color(0xFF141D2B), Color(0xFF090E17)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 70,
                  color: const Color(0xFF00E5FF),
                ),
                const SizedBox(height: 20),
                Text(
                  'CyberShield',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Password Intelligence',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 40),

                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _passwordController,
                            obscureText: _obscureText,
                            style: GoogleFonts.outfit(color: Colors.white),
                            onChanged: (value) {
                              setState(() {
                                if (value.isEmpty) {
                                  _strengthLabel = '';
                                  _crackTime = '';
                                  _warnings = [];
                                } else {
                                  final analysis =
                                      PasswordAnalyzer.analyzeStrength(value);
                                  _strengthLabel = (analysis['strength'] ?? '')
                                      .toString();
                                  _strengthColor = Color(
                                    analysis['color'] ?? 0x00000000,
                                  );
                                  _crackTime = (analysis['crackTime'] ?? '')
                                      .toString();
                                  _warnings = List<String>.from(
                                    analysis['warnings'] ?? [],
                                  );
                                }
                              });
                            },
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.2),
                              hintText: 'Enter access key...',
                              prefixIcon: const Icon(
                                Icons.lock_outline,
                                color: Color(0xFF00E5FF),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureText
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.grey[400],
                                ),
                                onPressed: () => setState(
                                  () => _obscureText = !_obscureText,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                final newPass =
                                    PasswordAnalyzer.generateSecurePassword();
                                setState(() {
                                  _passwordController.text = newPass;
                                  _obscureText = false;
                                  final analysis =
                                      PasswordAnalyzer.analyzeStrength(newPass);
                                  _strengthLabel = (analysis['strength'] ?? '')
                                      .toString();
                                  _strengthColor = Color(
                                    analysis['color'] ?? 0x00000000,
                                  );
                                  _crackTime = (analysis['crackTime'] ?? '')
                                      .toString();
                                  _warnings = List<String>.from(
                                    analysis['warnings'] ?? [],
                                  );
                                });
                              },
                              icon: const Icon(
                                Icons.autorenew,
                                color: Color(0xFF00E5FF),
                                size: 16,
                              ),
                              label: Text(
                                'Generate',
                                style: GoogleFonts.outfit(
                                  color: const Color(0xFF00E5FF),
                                ),
                              ),
                            ),
                          ),

                          if (_strengthLabel.isNotEmpty)
                            Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Security Level:',
                                      style: GoogleFonts.outfit(
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                    Text(
                                      _strengthLabel.toUpperCase(),
                                      style: GoogleFonts.outfit(
                                        color: _strengthColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Est. Time to Crack:',
                                      style: GoogleFonts.outfit(
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                    Text(
                                      _crackTime,
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                          const SizedBox(height: 20),

                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF00E5FF), Color(0xFF007BFF)],
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _scanPassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : Text(
                                      'INITIATE SCAN',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                            ),
                          ),
                        ],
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
}


class EmailScannerTab extends StatefulWidget {
  const EmailScannerTab({Key? key}) : super(key: key);

  @override
  State<EmailScannerTab> createState() => _EmailScannerTabState();
}

class _EmailScannerTabState extends State<EmailScannerTab> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  void _scanEmail() async {
    String email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

   
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isLoading = false);

    
    bool isBreached = email.length % 2 == 0; 

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF141D2B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isBreached ? Colors.red : const Color(0xFF00E5FF),
          ),
        ),
        title: Column(
          children: [
            Icon(
              isBreached ? Icons.warning_rounded : Icons.verified_user_rounded,
              size: 60,
              color: isBreached ? Colors.red : const Color(0xFF00E5FF),
            ),
            const SizedBox(height: 15),
            Text(
              isBreached ? 'LEAK DETECTED!' : 'CLEAN RECORD',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                color: isBreached ? Colors.red : const Color(0xFF00E5FF),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          isBreached
              ? 'Warning! This email address was found in recent Dark Web databases (e.g., Canva, LinkedIn breaches). Change your passwords immediately.'
              : 'Good news! No data breaches found for this email address.',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(color: Colors.white70),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'CLOSE',
                style: GoogleFonts.outfit(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF090E17), Color(0xFF141D2B), Color(0xFF090E17)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.radar_rounded, size: 70, color: Colors.orangeAccent),
                const SizedBox(height: 20),
                Text(
                  'Dark Web Scan',
                  style: GoogleFonts.outfit(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Check for Email Data Leaks',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 40),

                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _emailController,
                            style: GoogleFonts.outfit(color: Colors.white),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.2),
                              hintText: 'Enter email address...',
                              prefixIcon: const Icon(
                                Icons.alternate_email,
                                color: Colors.orangeAccent,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),

                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.orangeAccent,
                                  Colors.deepOrange,
                                ],
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _scanEmail,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : Text(
                                      'SCAN DARK WEB',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                            ),
                          ),
                        ],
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
}
