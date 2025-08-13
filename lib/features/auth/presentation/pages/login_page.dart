import 'package:flutter/material.dart';
import 'package:scumpoke/app/theme/app_theme.dart';
import 'package:scumpoke/shared/services/firebase_service.dart';
import 'package:scumpoke/features/room/presentation/pages/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  late AnimationController _titleController;
  late AnimationController _formController;
  late Animation<double> _titleAnimation;
  late Animation<double> _formAnimation;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isPokeMaster = false;
  final _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _formController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _titleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.elasticOut),
    );

    _formAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _formController, curve: Curves.easeOutBack),
    );

    _titleController.forward();
    Future.delayed(const Duration(milliseconds: 500), () {
      _formController.forward();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _formController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Sign in anonymously
        final userCredential = await _firebaseService.signInAnonymously();
        if (userCredential != null) {
          // Create user profile
          await _firebaseService.createUser(
            name: _nameController.text.trim(),
            isPokeMaster: _isPokeMaster,
          );

          // Get the created user
          final user = await _firebaseService.getUser(userCredential.user!.uid);
          if (user != null) {
            // Navigate to home page
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => HomePage(user: user)),
              );
            }
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.backgroundColor, AppTheme.surfaceColor],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Title Section
                AnimatedBuilder(
                  animation: _titleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _titleAnimation.value,
                      child: Column(
                        children: [
                          Text(
                            'SCUMPOKE',
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(shadows: AppTheme.neonShadow),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Planning Poker for the Scum',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: AppTheme.textSecondaryColor,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Spacer(flex: 1),

                // Form Section
                AnimatedBuilder(
                  animation: _formAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, 50 * (1 - _formAnimation.value)),
                      child: Opacity(
                        opacity: _formAnimation.value,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Join the Scum',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 24),

                                  // Name Input
                                  TextFormField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Your Scum Name',
                                      hintText: 'Enter your name',
                                      prefixIcon: Icon(Icons.person),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter your name';
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 24),

                                  // Role Selection
                                  Text(
                                    'Choose Your Role',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),

                                  Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(
                                            () => _isPokeMaster = false,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: !_isPokeMaster
                                                  ? AppTheme.secondaryColor
                                                  : AppTheme.surfaceColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: AppTheme.secondaryColor,
                                                width: 2,
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                Icon(
                                                  Icons.people,
                                                  color: !_isPokeMaster
                                                      ? AppTheme.backgroundColor
                                                      : AppTheme.secondaryColor,
                                                  size: 32,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Scum',
                                                  style: TextStyle(
                                                    color: !_isPokeMaster
                                                        ? AppTheme
                                                              .backgroundColor
                                                        : AppTheme
                                                              .secondaryColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  'Vote on stories',
                                                  style: TextStyle(
                                                    color: !_isPokeMaster
                                                        ? AppTheme
                                                              .backgroundColor
                                                              .withOpacity(0.8)
                                                        : AppTheme
                                                              .textSecondaryColor,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => setState(
                                            () => _isPokeMaster = true,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: _isPokeMaster
                                                  ? AppTheme.primaryColor
                                                  : AppTheme.surfaceColor,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: AppTheme.primaryColor,
                                                width: 2,
                                              ),
                                            ),
                                            child: Column(
                                              children: [
                                                Icon(
                                                  Icons.emoji_events,
                                                  color: _isPokeMaster
                                                      ? AppTheme.backgroundColor
                                                      : AppTheme.primaryColor,
                                                  size: 32,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Poke Master',
                                                  style: TextStyle(
                                                    color: _isPokeMaster
                                                        ? AppTheme
                                                              .backgroundColor
                                                        : AppTheme.primaryColor,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Text(
                                                  'Manage the table',
                                                  style: TextStyle(
                                                    color: _isPokeMaster
                                                        ? AppTheme
                                                              .backgroundColor
                                                              .withOpacity(0.8)
                                                        : AppTheme
                                                              .textSecondaryColor,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 32),

                                  // Login Button
                                  ElevatedButton(
                                    onPressed: _isLoading ? null : _handleLogin,
                                    child: _isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppTheme.backgroundColor,
                                                  ),
                                            ),
                                          )
                                        : const Text('Enter the Scum'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
