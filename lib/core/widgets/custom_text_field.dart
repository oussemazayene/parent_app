import 'package:flutter/material.dart';
import 'package:parent_app/app/theme.dart';



class CustomTextField extends StatelessWidget {


  final String hint;

  final IconData icon;

  final bool obscureText;

  final TextEditingController? controller;

  final Widget? suffixIcon;

  final String? Function(String?)? validator;



  const CustomTextField({

    super.key,

    required this.hint,

    required this.icon,

    this.obscureText = false,

    this.controller,

    this.suffixIcon,

    this.validator,

  });



  @override
  Widget build(BuildContext context) {


    return TextFormField(

      controller: controller,

      obscureText: obscureText,


      validator: validator,


      decoration: InputDecoration(


        hintText: hint,


        prefixIcon: Icon(

          icon,

          color: AppTheme.primary,

        ),


        suffixIcon: suffixIcon,


        filled: true,


        fillColor: Colors.white,


        border: OutlineInputBorder(

          borderRadius:
              BorderRadius.circular(18),

          borderSide: BorderSide.none,

        ),


        contentPadding:
            const EdgeInsets.all(18),


      ),

    );

  }

}