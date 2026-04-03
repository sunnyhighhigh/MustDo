import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:must_do_app/firebase_options.dart';
import 'package:must_do_app/providers/value_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MustDoApp());
}

class MustDoApp extends StatelessWidget {
  const MustDoApp({super.key, this.forcePreviewMode = false});

  final bool forcePreviewMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Must Do',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E847F),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF1C2A29),
          displayColor: const Color(0xFF1C2A29),
        ),
        useMaterial3: true,
      ),
      home: _AppBootstrap(forcePreviewMode: forcePreviewMode),
    );
  }
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap({required this.forcePreviewMode});

  final bool forcePreviewMode;

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  late final Future<_BootstrapState> _bootstrapFuture = _bootstrap();

  Future<_BootstrapState> _bootstrap() async {
    if (widget.forcePreviewMode) {
      return const _BootstrapState.preview();
    }

    final options = DefaultFirebaseOptions.currentPlatform;
    if (options == null) {
      return const _BootstrapState.setupRequired();
    }

    await Firebase.initializeApp(options: options);
    return const _BootstrapState.ready();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BootstrapState>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _LoadingScreen();
        }

        if (snapshot.hasError) {
          return _BootstrapErrorScreen(error: snapshot.error.toString());
        }

        final state = snapshot.data ?? const _BootstrapState.setupRequired();
        switch (state.mode) {
          case _BootstrapMode.preview:
            return const MustDoHomePage(
              bannerMessage: 'Preview mode is active. Firebase sign-in is bypassed.',
            );
          case _BootstrapMode.setupRequired:
            return const _FirebaseSetupScreen();
          case _BootstrapMode.ready:
            return StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, authSnapshot) {
                if (authSnapshot.connectionState == ConnectionState.waiting) {
                  return const _LoadingScreen();
                }

                final user = authSnapshot.data;
                if (user == null) {
                  return const _AuthScreen();
                }

                return MustDoHomePage(
                  userId: user.uid,
                  userEmail: user.email,
                  onSignOut: () => FirebaseAuth.instance.signOut(),
                );
              },
            );
        }
      },
    );
  }
}

enum _BootstrapMode { ready, setupRequired, preview }

class _BootstrapState {
  const _BootstrapState._(this.mode);

  const _BootstrapState.ready() : this._(_BootstrapMode.ready);

  const _BootstrapState.setupRequired() : this._(_BootstrapMode.setupRequired);

  const _BootstrapState.preview() : this._(_BootstrapMode.preview);

  final _BootstrapMode mode;
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _BootstrapErrorScreen extends StatelessWidget {
  const _BootstrapErrorScreen({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Firebase failed to start',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(error),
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

class _FirebaseSetupScreen extends StatefulWidget {
  const _FirebaseSetupScreen();

  @override
  State<_FirebaseSetupScreen> createState() => _FirebaseSetupScreenState();
}

class _FirebaseSetupScreenState extends State<_FirebaseSetupScreen> {
  bool _previewMode = false;

  @override
  Widget build(BuildContext context) {
    if (_previewMode) {
      return const MustDoHomePage(
        bannerMessage: 'Preview mode is active. Configure Firebase to enforce sign-in.',
      );
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Card(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Firebase setup still needs your project keys',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'This app is prepared for Firebase Hosting and email/password sign-in, but your Firebase project is not bound yet.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Next commands:',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    const SelectableText(
                      '1. firebase login\n'
                      '2. flutterfire configure --project <your-firebase-project-id>\n'
                      '3. flutter pub get\n'
                      '4. flutter build web\n'
                      '5. firebase deploy',
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _previewMode = true;
                        });
                      },
                      child: const Text('Preview app'),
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

class _AuthScreen extends StatefulWidget {
  const _AuthScreen();

  @override
  State<_AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<_AuthScreen> {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _createAccount = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      if (_createAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (error) {
      setState(() {
        _errorMessage = error.message ?? 'Authentication failed.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider()
          ..setCustomParameters(const {'prompt': 'select_account'});
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        await _googleSignIn.initialize();
        final googleUser = await _googleSignIn.authenticate();
        final googleAuth = googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (error) {
      setState(() {
        _errorMessage = error.message ?? 'Google sign-in failed.';
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Must Do',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _createAccount
                          ? 'Create your account to protect the app.'
                          : 'Sign in to unlock your task list.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: Text(
                          _isSubmitting
                              ? 'Working...'
                              : _createAccount
                                  ? 'Create account'
                                  : 'Sign in',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isSubmitting ? null : _signInWithGoogle,
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Continue with Google'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              setState(() {
                                _createAccount = !_createAccount;
                              });
                            },
                      child: Text(
                        _createAccount
                            ? 'Already have an account? Sign in'
                            : 'Need an account? Create one',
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

class MustDoHomePage extends StatefulWidget {
  const MustDoHomePage({
    super.key,
    this.userId,
    this.userEmail,
    this.onSignOut,
    this.bannerMessage,
  });

  final String? userId;
  final String? userEmail;
  final VoidCallback? onSignOut;
  final String? bannerMessage;

  @override
  State<MustDoHomePage> createState() => _MustDoHomePageState();
}

class _MustDoHomePageState extends State<MustDoHomePage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _taskController = TextEditingController();
  late final AnimationController _waveController;
  late final TaskBoardController _taskBoardController;
  bool _isAddButtonHovered = false;

  @override
  void initState() {
    super.initState();
    _taskBoardController = TaskBoardController(userId: widget.userId);
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _taskController.dispose();
    _taskBoardController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    await _taskBoardController.addTask(_taskController.text);
    _taskController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _WavePainter(progress: _waveController.value),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: AnimatedBuilder(
              animation: _taskBoardController,
              builder: (context, _) {
                final tasks = _taskBoardController.tasks;
                final completedTasks = _taskBoardController.completedTasks;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 900;
                    final isTablet = constraints.maxWidth >= 600;
                    final horizontalPadding =
                        isWide ? 32.0 : isTablet ? 24.0 : 16.0;
                    final verticalSpacing = isTablet ? 28.0 : 20.0;
                    final contentWidth = isWide ? 960.0 : 720.0;
                    final heroTitleStyle = (isWide
                            ? theme.textTheme.displayMedium
                            : isTablet
                                ? theme.textTheme.displaySmall
                                : theme.textTheme.headlineMedium)
                        ?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        );
                    final heroSubtitleStyle = (isWide
                            ? theme.textTheme.headlineSmall
                            : isTablet
                                ? theme.textTheme.titleLarge
                                : theme.textTheme.bodyLarge)
                        ?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: isWide ? FontWeight.w600 : FontWeight.w500,
                        );
                    final sectionTitleStyle = (isWide
                            ? theme.textTheme.headlineSmall
                            : isTablet
                                ? theme.textTheme.titleLarge
                                : theme.textTheme.titleLarge)
                        ?.copyWith(fontWeight: FontWeight.w800);

                    final addTaskSection = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No excuses, Just Actions',
                          style: sectionTitleStyle,
                        ),
                        const SizedBox(height: 12),
                        if (widget.bannerMessage != null) ...[
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBF1FF),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              widget.bannerMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: const Color(0xFF0C5578),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        if (isTablet)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _taskController,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    _addTask();
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Enter Task',
                                    filled: true,
                                    fillColor: const Color(0xFFFFCC80),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(18),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              _AddTaskButton(
                                isHovered: _isAddButtonHovered,
                                isWide: isWide,
                                isTablet: isTablet,
                                onHoverChanged: (hovered) {
                                  setState(() {
                                    _isAddButtonHovered = hovered;
                                  });
                                },
                                onPressed: () {
                                  _addTask();
                                },
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _taskController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  _addTask();
                                },
                                decoration: InputDecoration(
                                  hintText: 'Enter Task',
                                  filled: true,
                                  fillColor: const Color(0xFFFFCC80),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _AddTaskButton(
                                isHovered: _isAddButtonHovered,
                                isWide: isWide,
                                isTablet: isTablet,
                              onHoverChanged: (hovered) {
                                setState(() {
                                  _isAddButtonHovered = hovered;
                                });
                              },
                              onPressed: () {
                                _addTask();
                              },
                            ),
                            ],
                          ),
                      ],
                    );

                    final taskListSection = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task List',
                          style: sectionTitleStyle?.copyWith(
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [Color(0xFF1565C0), Color(0xFFC62828)],
                              ).createShader(const Rect.fromLTWH(0, 0, 220, 40)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (tasks.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.82),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'No Tasks! Earned your Reward of Happiness',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                foreground: Paint()
                                  ..shader = const LinearGradient(
                                    colors: [Color(0xFF1976D2), Color(0xFF2E9F66)],
                                  ).createShader(
                                    const Rect.fromLTWH(0, 0, 320, 32),
                                  ),
                              ),
                            ),
                          )
                        else
                          ...tasks.map(
                            (task) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _TaskCard(
                                task: task,
                                onChanged: (value) {
                                  _taskBoardController.toggleTask(task, value);
                                },
                                isWide: isWide,
                                isTablet: isTablet,
                              ),
                            ),
                          ),
                      ],
                    );

                    return Center(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentWidth),
                          child: ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding,
                              vertical: 24,
                            ),
                            children: [
                              Container(
                                padding: EdgeInsets.all(isTablet ? 28 : 22),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1E847F),
                                      Color(0xFF65B8A6),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.userEmail != null ||
                                        widget.onSignOut != null)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              widget.userEmail ?? 'Signed in',
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                color: Colors.white.withValues(
                                                  alpha: 0.85,
                                                ),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          if (widget.onSignOut != null)
                                            TextButton(
                                              onPressed: widget.onSignOut,
                                              child: const Text('Sign out'),
                                            ),
                                        ],
                                      ),
                                    Text('Must Do', style: heroTitleStyle),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tomorrow May Never Come',
                                      style: heroSubtitleStyle,
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      'Tasks Done',
                                      style: sectionTitleStyle?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    if (completedTasks.isEmpty)
                                      Text(
                                        'Complete a task to see it here for 1 week.',
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                          color: Colors.white.withValues(
                                            alpha: 0.84,
                                          ),
                                        ),
                                      )
                                    else
                                      Wrap(
                                        spacing: 10,
                                        runSpacing: 10,
                                        children: completedTasks
                                            .map(
                                              (task) => _CompletedTaskChip(
                                                title: task.title,
                                                onDelete: () {
                                                  _taskBoardController
                                                      .deleteCompletedTask(task);
                                                },
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Completed tasks auto-deletes after 1 week',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.78,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: verticalSpacing),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: addTaskSection),
                                    const SizedBox(width: 28),
                                    Expanded(child: taskListSection),
                                  ],
                                )
                              else ...[
                                addTaskSection,
                                SizedBox(height: verticalSpacing),
                                taskListSection,
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEAF4FF),
          Color(0xFFD9EBFF),
          Color(0xFFC7E0FF),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, fillPaint);

    _drawWave(
      canvas,
      size,
      amplitude: 22,
      wavelength: size.width * 0.9,
      verticalOffset: size.height * 0.28,
      color: const Color(0xFF64B5F6).withValues(alpha: 0.28),
      phaseShift: progress * 2 * pi,
    );
    _drawWave(
      canvas,
      size,
      amplitude: 28,
      wavelength: size.width * 0.72,
      verticalOffset: size.height * 0.48,
      color: const Color(0xFF1E88E5).withValues(alpha: 0.20),
      phaseShift: -progress * 2 * pi * 1.4,
    );
    _drawWave(
      canvas,
      size,
      amplitude: 18,
      wavelength: size.width * 1.1,
      verticalOffset: size.height * 0.72,
      color: const Color(0xFF1565C0).withValues(alpha: 0.16),
      phaseShift: progress * 2 * pi * 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double amplitude,
    required double wavelength,
    required double verticalOffset,
    required Color color,
    required double phaseShift,
  }) {
    final path = Path()..moveTo(0, verticalOffset);

    for (double x = 0; x <= size.width; x += 8) {
      final y =
          verticalOffset + amplitude * sin((x / wavelength) * 2 * pi + phaseShift);
      path.lineTo(x, y);
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onChanged,
    required this.isWide,
    required this.isTablet,
  });

  final MustDoTask task;
  final ValueChanged<bool?> onChanged;
  final bool isWide;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    return _HoverableTaskCard(
      task: task,
      onChanged: onChanged,
      isWide: isWide,
      isTablet: isTablet,
    );
  }
}

class _AddTaskButton extends StatelessWidget {
  const _AddTaskButton({
    required this.isHovered,
    required this.isWide,
    required this.isTablet,
    required this.onHoverChanged,
    required this.onPressed,
  });

  final bool isHovered;
  final bool isWide;
  final bool isTablet;
  final ValueChanged<bool> onHoverChanged;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: AnimatedScale(
        scale: isHovered ? 1.08 : 1,
        duration: const Duration(milliseconds: 180),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF1565C0).withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [],
          ),
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: Size(
                isTablet ? (isWide ? 88 : 80) : double.infinity,
                isWide ? 68 : 56,
              ),
            ),
            child: Icon(
              Icons.add,
              size: isWide ? 30 : isTablet ? 26 : 24,
            ),
          ),
        ),
      ),
    );
  }
}

class _HoverableTaskCard extends StatefulWidget {
  const _HoverableTaskCard({
    required this.task,
    required this.onChanged,
    required this.isWide,
    required this.isTablet,
  });

  final MustDoTask task;
  final ValueChanged<bool?> onChanged;
  final bool isWide;
  final bool isTablet;

  @override
  State<_HoverableTaskCard> createState() => _HoverableTaskCardState();
}

class _HoverableTaskCardState extends State<_HoverableTaskCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardPadding = widget.isWide ? 22.0 : widget.isTablet ? 18.0 : 16.0;
    final taskTitleStyle = (widget.isWide
            ? theme.textTheme.headlineSmall
            : widget.isTablet
                ? theme.textTheme.titleLarge
                : theme.textTheme.titleMedium)
        ?.copyWith(
          fontWeight: FontWeight.w700,
          decoration: widget.task.isDone
              ? TextDecoration.lineThrough
              : TextDecoration.none,
          color: widget.task.isDone
              ? const Color(0xFF6D7D79)
              : const Color(0xFF1C2A29),
        );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.identity()..setTranslationRaw(0, _isHovered ? -3 : 0, 0),
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: _isHovered
              ? const Color(0xFFFFF176)
              : const Color(0xFFFFF59D),
          borderRadius: BorderRadius.circular(22),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: const Color(0xFFB38F00).withValues(alpha: 0.20),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Checkbox(value: widget.task.isDone, onChanged: widget.onChanged),
            const SizedBox(width: 8),
            Expanded(child: Text(widget.task.title, style: taskTitleStyle)),
          ],
        ),
      ),
    );
  }
}

class _CompletedTaskChip extends StatelessWidget {
  const _CompletedTaskChip({
    required this.title,
    required this.onDelete,
  });

  final String title;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: 8),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
