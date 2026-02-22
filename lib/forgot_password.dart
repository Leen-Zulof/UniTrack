import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:unitrack_project/app_string.dart';

class forgot_pass extends StatefulWidget {
   forgot_pass({super.key});

  @override
  State<forgot_pass> createState() => _forgot_passState();
}

class _forgot_passState extends State<forgot_pass> {
  TextEditingController emailController = TextEditingController();
  GlobalKey<FormState> ForgotPass = GlobalKey<FormState>();
  bool _isSending = false;
  final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> resetPassword() async { 
    final email = emailController.text.trim();
    if (email.isEmpty || !_emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.tr(context, 'err_invalid_email'))));
      return;
    }

    setState(() { _isSending = true; });

    try {
      print('Attempting to send password reset email to: $email');
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      print('Password reset email sent successfully');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.tr(context, 'reset_success')+'$email')));
      Future.delayed(Duration(seconds: 2), () {
        if (mounted) Navigator.pop(context);
      });
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      if (!mounted) return;
      String errorMessage = AppStrings.tr(context, 'err_generic_send');
      if (e.code == 'user-not-found') {
        errorMessage = AppStrings.tr(context, 'err_no_user');
      } else if (e.code == 'invalid-email') {
        errorMessage = AppStrings.tr(context, 'err_invalid_email_fp');
      } else if (e.code == 'too-many-requests') {
        errorMessage = AppStrings.tr(context, 'err_too_many');
      } else {
        errorMessage = e.message ?? AppStrings.tr(context, 'err_generic_send');
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage)));
    } catch (e) {
      print('Unexpected error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() { _isSending = false; });
    }
  }  

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.tr(context, 'forgot_pass_title')),
      ),
      body: Form(
        key: ForgotPass,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month, size: 50, color: Colors.blueAccent,),
                  SizedBox(width: 10,),
                  Text(
                    "UniTrack",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20,),

              Text(
                AppStrings.tr(context, 'forgot_pass_subtitle'),
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
          
              SizedBox(height: 100,),
          
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: InputDecoration(
                    label: Text(AppStrings.tr(context, 'email')),
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return AppStrings.tr(context, 'err_empty_email');
                    if (!_emailRegex.hasMatch(value.trim())) return AppStrings.tr(context, 'err_invalid_email_fp');
                    return null;
                  },
                ),
              ),

              SizedBox(height: 10,),

              SizedBox(height: 10,),
          
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending ? null : () {
                    if (ForgotPass.currentState!.validate()) {
                      resetPassword();
                    }
                  },
                  child: _isSending ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(AppStrings.tr(context, 'reset_btn')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}