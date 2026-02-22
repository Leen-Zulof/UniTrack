import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'forgot_password.dart';
import 'package:provider/provider.dart'; 
import 'app_string.dart'; 
import 'main.dart'; 
import 'language_provider.dart';
import 'app_theme.dart';

class SignIn extends StatefulWidget {
  SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  String? email;
  //String? password;
  TextEditingController tecEmail = TextEditingController();
  TextEditingController tecPassword = TextEditingController();
  GlobalKey<FormState> SignInKey = GlobalKey<FormState>();

  final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  bool _obscurePassword = true;
  bool darkMode = false;
  bool _isLoading = false; 

Future signIn() async {
  setState(() {
    _isLoading = true; 
  });

  try {
    final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: tecEmail.text.trim(),
      password: tecPassword.text.trim(),
    );
    await userCredential.user!.reload();

    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('unitrack', (route) => false);
  } catch (e) {
    print("----------$e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Login Failed: ${e.toString()}")),
    );
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false; // Stop loading
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.blueAccent),
            onPressed: () {
              Provider.of<LanguageProvider>(context, listen: false).toggleLanguage();
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.wb_sunny : Icons.brightness_3,
                  color: themeProvider.isDarkMode ? Colors.yellow : Colors.blueGrey,
                ),
                onPressed: () {
                  themeProvider.toggleTheme(!themeProvider.isDarkMode);
                },
              );
            },
          ),
        ],
      ),
      body: Form(
        key: SignInKey,
        child: Center(
          child: SingleChildScrollView(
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
                    
                SizedBox(height: 50,),
                    
                Text(
                  AppStrings.tr(context, 'welcome_back'),
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                    
                    
                Text(
                  AppStrings.tr(context, 'sign_in_subtitle'),
                ),
            
                SizedBox(height: 50,),
            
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
                    
                Container(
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
                      border: OutlineInputBorder()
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
                    
                Padding(
                  padding: const EdgeInsets.only(left: 190),
                  child: Builder(
                    builder: (context) {
                      return TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => forgot_pass()) );
                        },
                        child: Text(AppStrings.tr(context, 'forgot_password'))
                      );
                    }
                  ),
                ),
            
                SizedBox(height: 10,),
                    
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: ElevatedButton(
                    onPressed: _isLoading 
                      ? null // Disable button while loading to prevent multiple taps
                      : () {
                        if (SignInKey.currentState!.validate()) {
                          signIn();
                        }
                      },
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: _isLoading
                    ? SizedBox(
                      height: 20,
                      width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : Text(AppStrings.tr(context, 'sign_in_btn')),
                  ),
                ),
                    
                SizedBox(height: 30,),
            
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppStrings.tr(context, 'no_account')),
                    Builder(
                      builder: (context) {
                        return TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, 'signUp');
                          }, 
                          child: Text(AppStrings.tr(context, 'sign_up_link')),
                        );
                      }
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
