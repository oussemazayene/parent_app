import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/auth/data/auth_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}


class _RegisterScreenState extends State<RegisterScreen> {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final addressController = TextEditingController();


  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  bool loading = false;

  final authRepository = AuthRepository();


  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    addressController.dispose();
    super.dispose();
  }


  Future<void> register() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {

      await authRepository.register(
        fullName: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        address: addressController.text,
        password: passwordController.text,
      );

      if (!mounted) return;

      showMessage(context, "Account created successfully");

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );

    } on ApiException catch (e) {

      if (mounted) showMessage(context, e.message);

    } finally {

      if (mounted) setState(() => loading = false);

    }

  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xff8B7565),
        title: const Text(
          "Create Account",
        ),
      ),


      body: SingleChildScrollView(

        padding: const EdgeInsets.all(25),

        child: Form(

          key: _formKey,

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [


              const Text(
                "Parent Registration",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff6F5848),
                ),
              ),


              const SizedBox(height:10),


              const Text(
                "Create your account to hire a driver for your child",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),


              const SizedBox(height:30),



              buildField(
                controller:nameController,
                label:"Full Name",
                icon:Icons.person,
                validator:(value){
                  if(value==null || value.isEmpty){
                    return "Enter your name";
                  }
                  return null;
                },
              ),



              buildField(
                controller:emailController,
                label:"Email",
                icon:Icons.email,
                validator:(value){

                  if(value==null || !value.contains("@")){
                    return "Enter valid email";
                  }

                  return null;
                },
              ),



              buildField(
                controller:phoneController,
                label:"Phone Number",
                icon:Icons.phone,
                keyboard:TextInputType.phone,
                validator:(value){

                  if(value==null || value.length <8){
                    return "Enter valid phone number";
                  }

                  return null;
                },
              ),




              buildField(
                controller:addressController,
                label:"Address",
                icon:Icons.location_on,
                validator:(value){

                  if(value==null || value.isEmpty){
                    return "Enter address";
                  }

                  return null;
                },
              ),




              buildField(
                controller:passwordController,
                label:"Password",
                icon:Icons.lock,
                obscure:obscurePassword,

                suffix:IconButton(

                  icon:Icon(
                    obscurePassword
                    ? Icons.visibility
                    : Icons.visibility_off
                  ),

                  onPressed:(){

                    setState(() {
                      obscurePassword=!obscurePassword;
                    });

                  },

                ),


                validator:(value){

                  if(value==null || value.length <6){
                    return "Password minimum 6 characters";
                  }

                  return null;
                },


              ),




              buildField(

                controller:confirmPasswordController,

                label:"Confirm Password",

                icon:Icons.lock_outline,


                obscure:obscureConfirmPassword,


                suffix:IconButton(

                  icon:Icon(
                    obscureConfirmPassword
                    ? Icons.visibility
                    : Icons.visibility_off
                  ),


                  onPressed:(){

                    setState(() {

                      obscureConfirmPassword =
                      !obscureConfirmPassword;

                    });

                  },

                ),


                validator:(value){

                  if(value != passwordController.text){

                    return "Passwords do not match";

                  }

                  return null;

                },


              ),



              const SizedBox(height:30),




              SizedBox(

                width:double.infinity,

                height:55,


                child:ElevatedButton(

                  style:ElevatedButton.styleFrom(

                    backgroundColor:
                    const Color(0xffBFA58A),

                    shape:RoundedRectangleBorder(

                      borderRadius:
                      BorderRadius.circular(15),

                    ),

                  ),


                  onPressed: loading ? null : register,


                  child:Text(

                    loading ? "Creating account..." : "Create Account",

                    style:TextStyle(

                      fontSize:18,

                      color:Colors.white,

                    ),

                  ),


                ),

              ),




              const SizedBox(height:20),



              Center(

                child:TextButton(

                  onPressed:(){

                    Navigator.pop(context);

                  },

                  child:const Text(

                    "Already have an account? Login",

                    style:TextStyle(

                      color:Color(0xff8B7565),

                    ),

                  ),

                ),

              )


            ],

          ),

        ),

      ),

    );

  }





  Widget buildField({

    required TextEditingController controller,

    required String label,

    required IconData icon,

    String? Function(String?)? validator,

    bool obscure=false,

    TextInputType keyboard=TextInputType.text,

    Widget? suffix,


  }){


    return Padding(

      padding:
      const EdgeInsets.only(bottom:18),


      child:TextFormField(

        controller:controller,

        obscureText:obscure,

        keyboardType:keyboard,

        validator:validator,


        decoration:InputDecoration(

          labelText:label,

          prefixIcon:Icon(icon),

          suffixIcon:suffix,


          filled:true,

          fillColor:Colors.white,


          border:OutlineInputBorder(

            borderRadius:
            BorderRadius.circular(15),

            borderSide:BorderSide.none,

          ),


        ),


      ),


    );


  }


}