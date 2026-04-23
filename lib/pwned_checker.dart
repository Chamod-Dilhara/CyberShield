import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

class PwnedChecker {
  
  static Future<int> checkPassword(String password) async {
    try {
      
      var bytes = utf8.encode(password);
      var digest = sha1.convert(bytes);
      String hash = digest.toString().toUpperCase();

     
      String prefix = hash.substring(0, 5); 
      String suffix = hash.substring(5);    

    
      var url = Uri.parse('https://api.pwnedpasswords.com/range/$prefix');
      var response = await http.get(url);

      if (response.statusCode == 200) {
        
        List<String> lines = response.body.split('\n');
        for (String line in lines) {
          List<String> parts = line.split(':');
          if (parts[0] == suffix) {
           
            return int.parse(parts[1].trim()); 
          }
        }
        return 0; 
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      print("Error checking password: $e");
      return -1; 
    }
  }
}