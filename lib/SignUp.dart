import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:unitrack_project/main.dart';
import 'app_string.dart';

class SignUp extends StatefulWidget {
    SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  GlobalKey<FormState> SignUpKey = GlobalKey<FormState>();
  TextEditingController tecName = TextEditingController();
  TextEditingController tecEmail = TextEditingController();
  TextEditingController tecPassword = TextEditingController();
  TextEditingController tecConfirmPassword = TextEditingController();

  final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  Future signup() async {
    setState(() => _isLoading = true); 
    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: tecEmail.text.trim(),
        password: tecPassword.text.trim(),
      );

      final user = userCredential.user;
      if (user != null) {
        await userCredential.user!.updateDisplayName(tecName.text.trim());
        await userCredential.user!.reload();
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, 'signIn');
    } on FirebaseAuthException catch (e) {
      // Show Firebase errors to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? AppStrings.tr(context, 'err_occured'))),
      );
    } catch (e) {
      print(e);
    } finally {
      if (mounted) setState(() => _isLoading = false); 
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            Navigator.pushReplacementNamed(context, 'signIn');
          },
        ),
        title: Text(AppStrings.tr(context, 'sign_up_title')),
      ),
      body: Form(
        key: SignUpKey,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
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
            
                SizedBox(height: 100,),
            
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppStrings.tr(context, 'create_account'),
                      style: TextStyle(
                        fontSize: 20, 
                      ),
                    ),
                  ),
                ),
            
                SizedBox(height: 10,),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: TextFormField(
                    controller: tecName,
                    keyboardType: TextInputType.text,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      label: Text(AppStrings.tr(context, 'full_name')),
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.tr(context, 'err_name_empty');
                      } else if (!RegExp(r"^[a-zA-Z ]+$").hasMatch(value)) {
                        return AppStrings.tr(context, 'err_name_invalid');
                      } else if (value.length < 3) {
                        return AppStrings.tr(context, 'err_name_short');
                      }
                      return null;
                    },
                  ),
                ),
            
                SizedBox(height: 10,),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: TextFormField(
                    controller: tecEmail,
                    keyboardType: TextInputType.emailAddress,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      label: Text(AppStrings.tr(context, 'email')),
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if(value == null || value.isEmpty)
                        return AppStrings.tr(context, 'err_empty_email');
                      if (!emailRegex.hasMatch(value)) {
                        return AppStrings.tr(context, 'err_invalid_email');
                      }
                    },
                  ),
                ),
            
                SizedBox(height: 10,),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: TextFormField(
                    controller: tecPassword,
                    obscureText: _obscurePassword, 
                    keyboardType: TextInputType.visiblePassword,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      label: Text(AppStrings.tr(context, 'password')),
                      prefixIcon: Icon(Icons.lock),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        }, 
                        icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value){
                      if(value == null || value.isEmpty){
                        return AppStrings.tr(context, 'err_empty_pass');
                      }else if (value.length < 6){
                        return AppStrings.tr(context, 'err_pass_short');
                      }else if (!RegExp(r'[A-Za-z]').hasMatch(value)) {
                        return AppStrings.tr(context, 'err_pass_letter');
                      }else if (!RegExp(r'[0-9]').hasMatch(value)) {
                        return AppStrings.tr(context, 'err_pass_number');
                      }else if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
                        return AppStrings.tr(context, 'err_pass_symbol');
                      }
                        return null;
                    },
                  ),
                ),
            
                SizedBox(height: 10,),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: TextFormField(
                    controller: tecConfirmPassword,
                    obscureText: _obscureConfirmPassword, 
                    keyboardType: TextInputType.visiblePassword,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      label: Text(AppStrings.tr(context, 'confirm_password' )),
                      prefixIcon: Icon(Icons.lock),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                          _obscureConfirmPassword = !_obscureConfirmPassword;
                        });
                        }, 
                        icon: Icon(
                          _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppStrings.tr(context, 'err_pass_confirm');
                      } else if (value != tecPassword.text) {
                        return AppStrings.tr(context, 'err_pass_mismatch');
                      }
                      return null;
                    },
                  ),
                ),
            
                SizedBox(height: 50,),
            
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: ElevatedButton(
                    // If loading, disable button by passing null to onPressed
                    onPressed: _isLoading 
                        ? null 
                        : () {
                          if (SignUpKey.currentState!.validate()) {
                            signup();
                          }
                        },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    ),
                    child: _isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : Text(AppStrings.tr(context, 'sign_up_title')),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
