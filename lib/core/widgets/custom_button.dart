import 'package:flutter/material.dart';
import 'package:parent_app/app/theme.dart';


class CustomButton extends StatelessWidget {


  final String text;
  final VoidCallback? onPressed;


  const CustomButton({

    super.key,

    required this.text,

    required this.onPressed,

  });



  @override
  Widget build(BuildContext context) {


    return SizedBox(

      width: double.infinity,

      height: 55,


      child: ElevatedButton(


        onPressed: onPressed,


        style: ElevatedButton.styleFrom(

          backgroundColor: AppTheme.primary,


          shape: RoundedRectangleBorder(

            borderRadius: BorderRadius.circular(18),

          ),

        ),



        child: Text(

          text,

          style: const TextStyle(

            fontSize: 18,

            color: Colors.white,

            fontWeight: FontWeight.bold,

          ),

        ),

      ),
    );
  }
}
