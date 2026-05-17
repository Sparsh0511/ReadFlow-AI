import 'package:shared_preferences/shared_preferences.dart';
import '../models/script_model.dart';

class ScriptService {
  static const String _scriptsKey = 'readflow_scripts';
  static const int maxScriptsLimit = 20;

  // Retrieve all scripts
  static Future<List<ScriptModel>> getScripts() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? scriptJsons = prefs.getStringList(_scriptsKey);
    
    if (scriptJsons == null) return [];
    
    return scriptJsons
        .map((jsonStr) => ScriptModel.fromJson(jsonStr))
        .toList();
  }

  // Save a new script (enforcing 20 limit)
  static Future<void> saveScript(ScriptModel script) async {
    final prefs = await SharedPreferences.getInstance();
    List<ScriptModel> currentScripts = await getScripts();
    
    // Check limit before adding new script
    if (currentScripts.length >= maxScriptsLimit) {
      throw Exception('Limit reached. Please delete some scripts to add more.');
    }
    
    // Put newest scripts at the top
    currentScripts.insert(0, script);
    
    final List<String> updatedJsons = currentScripts.map((s) => s.toJson()).toList();
    await prefs.setStringList(_scriptsKey, updatedJsons);
  }

  // Delete a script by id
  static Future<void> deleteScript(String id) async {
    final prefs = await SharedPreferences.getInstance();
    List<ScriptModel> currentScripts = await getScripts();
    
    currentScripts.removeWhere((script) => script.id == id);
    
    final List<String> updatedJsons = currentScripts.map((s) => s.toJson()).toList();
    await prefs.setStringList(_scriptsKey, updatedJsons);
  }
}
