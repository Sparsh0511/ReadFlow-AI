import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/script_model.dart';
import '../services/script_service.dart';

class AiScriptGeneratorScreen extends StatefulWidget {
  const AiScriptGeneratorScreen({super.key});

  @override
  State<AiScriptGeneratorScreen> createState() =>
      _AiScriptGeneratorScreenState();
}

class _AiScriptGeneratorScreenState extends State<AiScriptGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _isGenerating = false;
  String _generatedScript = '';
  int _promptLength = 0;

  @override
  void initState() {
    super.initState();
    _promptController.addListener(() {
      setState(() {
        _promptLength = _promptController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _generateScript() async {
    if (_promptController.text.trim().isEmpty) return;

    final user = FirebaseAuth.instance.currentUser!;
    final userId = user?.uid ?? 'anonymous';

    setState(() {
      _isGenerating = true;
      _generatedScript = '';
    });

    try {
      final response = await http.post(
        Uri.parse(
          'https://us-central1-readflow-e2e2e.cloudfunctions.net/generateText',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': _promptController.text, 'userId': userId}),
      );

      if (mounted) {
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          setState(() {
            _isGenerating = false;
            if (data is Map && data.containsKey('text')) {
              _generatedScript = data['text'].toString();
            } else if (data is Map && data.containsKey('result')) {
              _generatedScript = data['result'].toString();
            } else if (data is Map && data.containsKey('script')) {
              _generatedScript = data['script'].toString();
            } else {
              _generatedScript = data.toString();
            }
          });
        } else {
          setState(() {
            _isGenerating = false;
            _generatedScript =
                'Error: Failed to generate script (Status ${response.statusCode})';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGenerating = false;
          _generatedScript = 'Error: Could not connect to AI service. $e';
        });
      }
    }
  }

  void _saveScript() async {
    if (_generatedScript.isEmpty) return;

    final script = ScriptModel(
      id: const Uuid().v4(),
      title:
          'AI Script: ${_promptController.text.split(' ').take(3).join(' ')}...',
      content: _generatedScript,
      createdAt: DateTime.now().toIso8601String(),
    );

    try {
      await ScriptService.saveScript(script);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Script saved to Library!')),
        );
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Storage Limit Reached'),
            content: Text(e.toString()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF221610)
          : const Color(0xFFf8f6f6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Script',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              'ReadFlow AI',
              style: TextStyle(
                fontSize: 12,
                color: primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.more_vert,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Script Prompt Area
            Row(
              children: [
                Icon(Icons.psychology, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'SCRIPT PROMPT',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? primaryColor.withValues(alpha: 0.05)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? primaryColor.withValues(alpha: 0.2)
                      : Colors.grey.shade300,
                ),
              ),
              child: Stack(
                children: [
                  TextField(
                    controller: _promptController,
                    maxLength: 500,
                    maxLines: 5,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          "Describe your script. e.g., 'Write a 2-minute intro for a tech review of the latest foldable phone, tone should be excited and professional.'",
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white54 : Colors.grey.shade500,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                      counterText: '', // Hide default counter
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 16,
                    child: Text(
                      '$_promptLength/500',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white54 : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Generate Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isGenerating ? null : _generateScript,
                icon: _isGenerating
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.auto_awesome, color: Colors.white),
                label: Text(
                  _isGenerating ? 'Generating...' : 'Generate with AI',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  shadowColor: primaryColor.withValues(alpha: 0.4),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'AI can make mistakes. Please review your script before recording.',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white54 : Colors.grey.shade600,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Generated Result Area
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.description, color: primaryColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'GENERATED RESULT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: _generatedScript.isNotEmpty ? _saveScript : null,
                  icon: const Icon(Icons.save, size: 16),
                  label: const Text(
                    'Save to Library',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(minHeight: 200),
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark
                    ? primaryColor.withValues(alpha: 0.05)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? primaryColor.withValues(alpha: 0.3)
                      : Colors.grey.shade300,
                  style: BorderStyle
                      .solid, // Should be dashed ideally, but solid for simplicity
                ),
              ),
              child: _generatedScript.isEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: isDark
                                ? primaryColor.withValues(alpha: 0.1)
                                : Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.auto_awesome,
                            size: 32,
                            color: isDark
                                ? primaryColor.withValues(alpha: 0.4)
                                : Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your generated script will appear here. Enter a prompt above to get started.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? Colors.white54
                                : Colors.grey.shade500,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      _generatedScript,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
