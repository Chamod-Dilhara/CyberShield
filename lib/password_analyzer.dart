import 'dart:math';

class PasswordAnalyzer {
  static final List<String> _commonSinglishPatterns = [
    'amma', 'thaththa', 'ayya', 'malli', 'akka', 'nangi',
    'sudu', 'pata', 'mali', 'nimal', 'kamal', 'sunil',
    'aadarayai', 'adare', 'srilanka', 'ceylon', 'lanka',
    'kella', 'kolla', '123', '2023', '2024', '2025', '2026'
  ];

  static Map<String, dynamic> analyzeStrength(String password) {
    int score = 0;
    List<String> warnings = [];
    bool hasSinglishPattern = false;

    if (password.isEmpty) {
      return {'score': 0, 'strength': 'Empty', 'color': 0xFFFF0000, 'warnings': [], 'crackTime': ''};
    }
    
    if (password.length < 6) {
      warnings.add("Password is too short. Minimum 8 characters needed.");
      return {'score': 1, 'strength': 'Very Weak', 'color': 0xFFFF0000, 'warnings': warnings, 'crackTime': 'Instant'};
    }

    if (password.length >= 8) score++;
    if (password.length >= 12) score++;

    if (RegExp(r'[A-Z]').hasMatch(password)) score++; 
    if (RegExp(r'[a-z]').hasMatch(password)) score++; 
    if (RegExp(r'[0-9]').hasMatch(password)) score++; 
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++; 

    String lowercasePassword = password.toLowerCase();
    for (String pattern in _commonSinglishPatterns) {
      if (lowercasePassword.contains(pattern)) {
        hasSinglishPattern = true;
        break;
      }
    }

    if (hasSinglishPattern) {
      score = (score / 2).floor();
      warnings.add("⚠️ VULNERABILITY DETECTED: Contains common local/Singlish patterns.");
    }

    String strengthLabel;
    int colorHex;

    if (score <= 2) {
      strengthLabel = 'Weak';
      colorHex = 0xFFFF4C4C; 
      warnings.add("Add numbers, uppercase letters, and symbols.");
    } else if (score == 3 || score == 4) {
      strengthLabel = 'Moderate';
      colorHex = 0xFFFFD166; 
    } else {
      strengthLabel = 'Strong';
      colorHex = 0xFF00E5FF; 
    }

    
    String crackTime = _calculateCrackTime(password);

    return {
      'score': score,
      'strength': strengthLabel,
      'color': colorHex,
      'warnings': warnings,
      'crackTime': crackTime, 
    };
  }


  static String _calculateCrackTime(String password) {
    int charsetSize = 0;
    if (RegExp(r'[a-z]').hasMatch(password)) charsetSize += 26;
    if (RegExp(r'[A-Z]').hasMatch(password)) charsetSize += 26;
    if (RegExp(r'[0-9]').hasMatch(password)) charsetSize += 10;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) charsetSize += 32;

    if (charsetSize == 0) return "Instant";

    
    double combinations = pow(charsetSize, password.length).toDouble();
    double seconds = combinations / 10000000000; 

    if (seconds < 1) return "Instantly 🚨";
    if (seconds < 60) return "${seconds.toStringAsFixed(0)} Seconds";
    if (seconds < 3600) return "${(seconds / 60).toStringAsFixed(0)} Minutes";
    if (seconds < 86400) return "${(seconds / 3600).toStringAsFixed(0)} Hours";
    if (seconds < 31536000) return "${(seconds / 86400).toStringAsFixed(0)} Days";
    if (seconds < 3153600000) return "${(seconds / 31536000).toStringAsFixed(0)} Years";
    return "Centuries ⏳🛡️";
  }

  static String generateSecurePassword() {
    const int length = 16; 
    const String lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const String uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const String numbers = '0123456789';
    const String symbols = '!@#\$%^&*()_+{}[]|:;<>,.?/~';
    const String allChars = lowercase + uppercase + numbers + symbols;
    final Random random = Random.secure(); 

    String password = '';
    password += lowercase[random.nextInt(lowercase.length)];
    password += uppercase[random.nextInt(uppercase.length)];
    password += numbers[random.nextInt(numbers.length)];
    password += symbols[random.nextInt(symbols.length)];

    for (int i = 4; i < length; i++) {
      password += allChars[random.nextInt(allChars.length)];
    }

    List<String> passwordChars = password.split('');
    passwordChars.shuffle(random);
    return passwordChars.join('');
  }
}