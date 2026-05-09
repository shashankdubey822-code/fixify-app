import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/enums.dart';
import '../models/app_user.dart';
import '../providers/supabase_provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';
import 'main_shell.dart';
import 'provider_dashboard_screen.dart';
import 'admin_panel_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      // DEMO CREDENTIALS CHECK (for UI preview as requested)
      if (password == 'admin123') {
        final demoEmail = email.toLowerCase();
        Widget? demoScreen;
        AppUser? mockUser;
        
        if (demoEmail == 'admin@fixify.com' || demoEmail == 'admin@fexify.com') {
          demoScreen = const AdminPanelScreen();
          mockUser = AppUser(id: '00000000-0000-0000-0000-000000000000', name: 'Admin User', email: email, role: UserRole.admin);
        } else if (demoEmail == 'provider@fixify.com' || demoEmail == 'provider@fexify.com') {
          demoScreen = const ProviderDashboardScreen();
          mockUser = AppUser(id: '00000000-0000-0000-0000-000000000001', name: 'Rahul Sharma', email: email, role: UserRole.provider);
        } else if (demoEmail == 'user@fixify.com' || demoEmail == 'user@fexify.com') {
          demoScreen = const MainShell();
          mockUser = AppUser(id: '00000000-0000-0000-0000-000000000007', name: 'Demo Customer', email: email, role: UserRole.customer);
        }

        if (demoScreen != null && mockUser != null) {
          // Set the state so other screens aren't blank
          ref.read(userProfileProvider.notifier).setMockUser(mockUser);
          
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => demoScreen!),
          );
          return;
        }
      }

      final service = ref.read(supabaseServiceProvider);
      final response = await service.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (response.user != null) {
        await ref.read(userProfileProvider.notifier).fetchProfile(response.user!.id);
        final user = ref.read(userProfileProvider);

        if (!mounted) return;

        Widget nextScreen;
        if (user == null) {
          nextScreen = const MainShell();
        } else {
          switch (user.role.name) {
            case 'provider':
              nextScreen = const ProviderDashboardScreen();
              break;
            case 'admin':
              nextScreen = const AdminPanelScreen();
              break;
            default:
              nextScreen = const MainShell();
          }
        }

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => nextScreen),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: ${e.toString()}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 80),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: FixifyTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home_repair_service,
                    size: 48,
                    color: FixifyTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: FixifyTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sign in to continue using Fixify',
                style: TextStyle(
                  fontSize: 16,
                  color: FixifyTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Email Address',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  hintText: 'name@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              const Text(
                'Password',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot Password?'),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Sign In'),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text('Sign Up'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
