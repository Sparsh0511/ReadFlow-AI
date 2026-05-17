import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../data/script_data.dart';
import '../main.dart';
import 'script_library_screen.dart';
import 'ai_script_generator_screen.dart';

class TeleprompterScreen extends StatefulWidget {
  final String? scriptContent;
  
  const TeleprompterScreen({super.key, this.scriptContent});

  @override
  State<TeleprompterScreen> createState() => _TeleprompterScreenState();
}

class _TeleprompterScreenState extends State<TeleprompterScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late Ticker _ticker;

  bool _isPlaying = false;
  bool _showUI = true;
  double _speed = 3.0; // 1 to 15
  double _fontSize = 48.0; // 20 to 120

  late String _scriptText;

  @override
  void initState() {
    super.initState();
    _scriptText = widget.scriptContent ?? ScriptData.paragraphs.join('\n\n\n');
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(covariant TeleprompterScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scriptContent != oldWidget.scriptContent) {
      setState(() {
        _scriptText = widget.scriptContent ?? ScriptData.paragraphs.join('\n\n\n');
      });
      _reset();
    }
  }



  void _onTick(Duration elapsed) {
    if (!_isPlaying) return;

    // speed 1 to 20. Similar to HTML speed calculation: speed * 0.4 per frame at 60fps.
    // 60 frames per sec = ~16ms per frame. Let's just use constant scroll delta per tick.
    double delta =
        _speed * 0.05; // 0.05px per frame gives a very slow base speed
    double newOffset = _scrollController.offset + delta;

    if (_scrollController.hasClients) {
      if (newOffset >= _scrollController.position.maxScrollExtent) {
        _pause();
        newOffset = _scrollController.position.maxScrollExtent;
      }
      _scrollController.jumpTo(newOffset);
    }
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _ticker.start();
      } else {
        _ticker.stop();
      }
    });
  }

  void _pause() {
    if (_isPlaying) {
      setState(() {
        _isPlaying = false;
        _ticker.stop();
      });
    }
  }

  void _reset() {
    _pause();
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showSettingsPanel() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Speed Control
                  Text(
                    'SPEED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_speed > 1) {
                            setState(() => _speed -= 1);
                            setModalState(() {});
                          }
                        },
                        child: Icon(Icons.remove_circle_outline, color: isDark ? Colors.white54 : Colors.black54, size: 28),
                      ),
                      Expanded(
                        child: Slider(
                          value: _speed,
                          min: 1,
                          max: 25,
                          activeColor: primaryColor,
                          inactiveColor: isDark ? Colors.white24 : Colors.black12,
                          onChanged: (val) {
                            setState(() => _speed = val);
                            setModalState(() {});
                          },
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (_speed < 25) {
                            setState(() => _speed += 1);
                            setModalState(() {});
                          }
                        },
                        child: Icon(Icons.add_circle_outline, color: isDark ? Colors.white54 : Colors.black54, size: 28),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Font Size Control
                  Text(
                    'SIZE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_fontSize > 20) {
                            setState(() => _fontSize -= 2);
                            setModalState(() {});
                          }
                        },
                        child: Icon(Icons.remove_circle_outline, color: isDark ? Colors.white54 : Colors.black54, size: 28),
                      ),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 20,
                          max: 120,
                          activeColor: primaryColor,
                          inactiveColor: isDark ? Colors.white24 : Colors.black12,
                          onChanged: (val) {
                            setState(() => _fontSize = val);
                            setModalState(() {});
                          },
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          if (_fontSize < 120) {
                            setState(() => _fontSize += 2);
                            setModalState(() {});
                          }
                        },
                        child: Icon(Icons.add_circle_outline, color: isDark ? Colors.white54 : Colors.black54, size: 28),
                      ),
                    ],
                  ),
                  SafeArea(
                    child: const SizedBox(height: 8),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      drawer: Drawer(
        backgroundColor: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: primaryColor,
              ),
              accountName: Text(FirebaseAuth.instance.currentUser?.displayName ?? 'User'),
              accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white24,
                backgroundImage: FirebaseAuth.instance.currentUser?.photoURL != null
                    ? NetworkImage(FirebaseAuth.instance.currentUser!.photoURL!)
                    : null,
                child: FirebaseAuth.instance.currentUser?.photoURL == null
                    ? const Icon(Icons.person, size: 40, color: Colors.white)
                    : null,
              ),
            ),
            ListTile(
              leading: Icon(Icons.folder, color: isDark ? Colors.white : Colors.black87),
              title: Text('Library', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ScriptLibraryScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.auto_fix_high, color: isDark ? Colors.white : Colors.black87),
              title: Text('Generate Scripts', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AiScriptGeneratorScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
              onTap: () async {
                await GoogleSignIn.instance.signOut();
                await FirebaseAuth.instance.signOut();
              },
            ),
          ],
        ),
      ),
      body: GestureDetector(
        onTap: () {
          setState(() {
            _showUI = !_showUI;
          });
        },
        child: Stack(
          children: [
            // Scrollable Content
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).size.height * 0.5,
                    bottom: MediaQuery.of(context).size.height * 1.5,
                    left: 32,
                    right: 32,
                  ),
                  child: Text(
                    _scriptText,
                    style: TextStyle(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                      color: isDark
                          ? Colors.white.withOpacity(0.9)
                          : Colors.black87,
                    ),
                    textAlign:
                        TextAlign.center, // or left depending on preference
                  ),
                ),
              ),
            ),

            // Top Bar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              top: _showUI ? 0 : -100,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 16.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Menu & Live Indicator
                      Row(
                        children: [
                          Builder(
                            builder: (ctx) => GestureDetector(
                              onTap: () => Scaffold.of(ctx).openDrawer(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark ? Colors.black45 : Colors.white60,
                                  border: Border.all(color: Colors.white24),
                                ),
                                child: Icon(
                                  Icons.menu,
                                  size: 20,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black45 : Colors.white60,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'LIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Theme Toggle and Settings
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              themeNotifier.value = isDark
                                  ? ThemeMode.light
                                  : ThemeMode.dark;
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark ? Colors.black45 : Colors.white60,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Icon(
                                isDark ? Icons.light_mode : Icons.dark_mode,
                                size: 20,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _showSettingsPanel,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark ? Colors.black45 : Colors.white60,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Icon(
                                Icons.settings,
                                size: 20,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Controls
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              bottom: _showUI ? 0 : -200,
              left: 0,
              right: 0,
              child: ClipRRect(
                child: BackdropFilter(
                  // Use a regular blur container instead of ImageFilter since it has deprecation notices for filter quality
                  filter: ColorFilter.mode(Colors.transparent, BlendMode.srcOver), // Just a dummy filter that works with BackdropFilter if we drop dart:ui
                  child: Container(
                    padding: const EdgeInsets.only(
                      top: 24,
                      bottom: 48,
                      left: 24,
                      right: 24,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.6)
                          : Colors.white.withOpacity(0.6),
                      border: Border(
                        top: BorderSide(
                          color: isDark ? Colors.white10 : Colors.black12,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Play/Pause and Reset Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 56 + 24), // Balance the row
                            GestureDetector(
                              onTap: _togglePlay,
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryColor.withValues(alpha: 0.4),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isPlaying ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 36,
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            GestureDetector(
                              onTap: _reset,
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark ? Colors.white10 : Colors.black12,
                                ),
                                child: Icon(
                                  Icons.reply,
                                  color: isDark ? Colors.white : Colors.black,
                                  size: 28,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
