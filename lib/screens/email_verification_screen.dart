import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/verification_service.dart';
import '../widgets/common_widgets.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  
  const EmailVerificationScreen({
    super.key,
    required this.email,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _verificationService = VerificationService();
  bool _isLoading = false;
  bool _canResend = true;
  int _resendCountdown = 0;

  @override
  void initState() {
    super.initState();
    _sendVerificationEmail();
  }

  Future<void> _sendVerificationEmail() async {
    setState(() => _isLoading = true);
    
    try {
      await _verificationService.sendEmailVerification(widget.email);
      
      if (mounted) {
        showSuccessSnackBar(
          context,
          'Verification email sent to ${widget.email}',
        );
        
        // Start countdown
        setState(() {
          _canResend = false;
          _resendCountdown = 60;
        });
        
        _startResendCountdown();
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startResendCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _resendCountdown > 0) {
        setState(() => _resendCountdown--);
        _startResendCountdown();
      } else if (mounted) {
        setState(() => _canResend = true);
      }
    });
  }

  Future<void> _checkVerificationStatus() async {
    setState(() => _isLoading = true);
    
    try {
      final authProvider = context.read<AuthProvider>();
      
      // First check if user is already verified locally
      if (authProvider.user?.emailVerified == true) {
        if (mounted) {
          showSuccessSnackBar(context, 'Email already verified!');
          Navigator.pushReplacementNamed(
            context,
            '/phone_verification',
            arguments: authProvider.user?.phone ?? '',
          );
        }
        return;
      }
      
      // If not verified locally, check with backend
      final token = authProvider.user?.token; // Get JWT token from user
      final isVerified = await _verificationService.checkEmailVerification(token: token);
      
      if (isVerified) {
        // Update user's verification status
        await authProvider.refreshUserData();
        
        if (mounted) {
          showSuccessSnackBar(context, 'Email verified successfully!');
          
          // Navigate to phone verification
          Navigator.pushReplacementNamed(
            context,
            '/phone_verification',
            arguments: authProvider.user?.phone ?? '',
          );
        }
      } else {
        if (mounted) {
          showErrorSnackBar(
            context,
            'Email not verified yet. Please check your inbox.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Your Email'),
        automaticallyImplyLeading: false,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              
              // Email Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  size: 60,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                'Check Your Email',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Description
              Text(
                'We\'ve sent a verification link to:',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              Text(
                widget.email,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Instructions Card
              Card(
                elevation: 0,
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Next Steps',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildInstructionItem('1. Open your email inbox'),
                      _buildInstructionItem('2. Click the verification link'),
                      _buildInstructionItem('3. Return here and tap "I\'ve Verified"'),
                      const SizedBox(height: 8),
                      Text(
                        '💡 Check your spam folder if you don\'t see it',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Verify Button
              PrimaryButton(
                text: 'I\'ve Verified My Email',
                onPressed: _checkVerificationStatus,
              ),
              
              const SizedBox(height: 16),
              
              // Resend Button
              TextButton.icon(
                onPressed: _canResend ? _sendVerificationEmail : null,
                icon: const Icon(Icons.refresh),
                label: Text(
                  _canResend
                      ? 'Resend Verification Email'
                      : 'Resend in ${_resendCountdown}s',
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Divider
              const Divider(),
              
              const SizedBox(height: 16),
              
              // Skip for now (optional)
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Skip Verification?'),
                      content: const Text(
                        'You won\'t be able to receive parcels for others until your account is verified. You can still create delivery requests.\n\nVerify later from your profile.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pushReplacementNamed(context, '/home');
                          },
                          child: const Text('Skip for Now'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Skip for Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(Icons.arrow_right, color: Colors.blue.shade700, size: 20),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.blue.shade900),
            ),
          ),
        ],
      ),
    );
  }
}
