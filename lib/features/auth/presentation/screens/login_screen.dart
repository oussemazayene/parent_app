import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/widgets/custom_button.dart';
import 'package:parent_app/core/widgets/custom_text_field.dart';


class LoginScreen extends StatefulWidget {

  const LoginScreen({super.key});


  @override
  State<LoginScreen> createState() => _LoginScreenState();

}



class _LoginScreenState extends State<LoginScreen> {


  bool hidePassword = true;


  final emailController = TextEditingController();

  final passwordController = TextEditingController();



  @override
  Widget build(BuildContext context) {


    return Scaffold(


      body: SafeArea(


        child: Padding(

          padding: const EdgeInsets.all(25),


          child: Column(


            crossAxisAlignment: CrossAxisAlignment.start,


            children: [


              const SizedBox(height: 50),



              Center(

                child: Column(

                  children: const [

                    Icon(

                      Icons.directions_car,

                      size: 80,

                      color: Color(0xFFC8A27A),

                    ),


                    SizedBox(height: 15),


                    Text(

                      "EduRide",

                      style: TextStyle(

                        fontSize: 32,

                        fontWeight: FontWeight.bold,

                        color: Color(0xFF6D4C41),

                      ),

                    ),

                  ],

                ),

              ),



              const SizedBox(height: 50),



              const Text(

                "Welcome Back 👋",

                style: TextStyle(

                  fontSize: 26,

                  fontWeight: FontWeight.bold,

                ),

              ),



              const SizedBox(height: 10),



              const Text(

                "Login to continue",

                style: TextStyle(

                  color: Colors.grey,

                  fontSize: 16,

                ),

              ),



              const SizedBox(height: 35),



              CustomTextField(

                hint: "Email",

                icon: Icons.email_outlined,

                controller: emailController,

              ),



              const SizedBox(height: 20),



              CustomTextField(

                hint: "Password",

                icon: Icons.lock_outline,

                obscureText: hidePassword,

                controller: passwordController,


                suffixIcon: IconButton(

                  icon: Icon(

                    hidePassword

                    ? Icons.visibility_off

                    : Icons.visibility,

                  ),


                  onPressed: (){

                    setState(() {

                      hidePassword = !hidePassword;

                    });

                  },

                ),

              ),



              Align(

                alignment: Alignment.centerRight,

                child: TextButton(

                  onPressed: (){},

                  child: const Text(

                    "Forgot Password?"

                  ),

                ),

              ),



              const SizedBox(height: 20),



              CustomButton(
                text: "Login",
                onPressed: (){

                  Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.home,
                  );

                },
              ),



              const Spacer(),



              Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [


                  const Text(

                    "Don't have an account?"

                  ),



                  TextButton(

                    onPressed: (){

                      Navigator.pushNamed(

                        context,

                        AppRoutes.register,

                      );

                    },


                    child: const Text(

                      "Create Account",

                    ),

                  )


                ],

              )

            ],

          ),

        ),

      ),

    );

  }
}