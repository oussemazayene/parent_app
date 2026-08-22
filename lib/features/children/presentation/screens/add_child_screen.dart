import 'package:flutter/material.dart';


class AddChildScreen extends StatefulWidget {

  const AddChildScreen({super.key});


  @override
  State<AddChildScreen> createState() => _AddChildScreenState();

}



class _AddChildScreenState extends State<AddChildScreen> {


  final nameController = TextEditingController();

  final ageController = TextEditingController();

  final schoolController = TextEditingController();

  final gradeController = TextEditingController();



  @override
  Widget build(BuildContext context) {


    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,

        title: const Text(

          "Add Child",

          style: TextStyle(

            color: Color(0xff6F5848),

            fontWeight: FontWeight.bold,

          ),

        ),

        iconTheme: const IconThemeData(

          color: Color(0xff6F5848),

        ),

      ),



      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),


        child: Column(

          children: [


            const CircleAvatar(

              radius:50,

              backgroundColor: Color(0xffE9DDCF),

              child: Icon(

                Icons.child_care,

                size:55,

                color: Color(0xff8B7565),

              ),

            ),



            const SizedBox(height:30),



            textField(

              controller:nameController,

              label:"Child Name",

              icon:Icons.person,

            ),



            const SizedBox(height:15),



            textField(

              controller:ageController,

              label:"Age",

              icon:Icons.cake,

              keyboard:TextInputType.number,

            ),



            const SizedBox(height:15),



            textField(

              controller:schoolController,

              label:"School",

              icon:Icons.school,

            ),



            const SizedBox(height:15),



            textField(

              controller:gradeController,

              label:"Grade",

              icon:Icons.class_,

            ),



            const SizedBox(height:35),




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


                onPressed:(){


                  ScaffoldMessenger.of(context)
                  .showSnackBar(

                    const SnackBar(

                      content:
                      Text(
                        "Child added successfully"
                      ),

                    ),

                  );


                  Navigator.pop(context);


                },


                child:const Text(

                  "Save Child",

                  style:TextStyle(

                    color:Colors.white,

                    fontSize:18,

                  ),

                ),

              ),

            )


          ],

        ),

      ),

    );

  }





  Widget textField({

    required TextEditingController controller,

    required String label,

    required IconData icon,

    TextInputType keyboard = TextInputType.text,

  }){


    return TextField(

      controller:controller,

      keyboardType:keyboard,


      decoration:InputDecoration(

        labelText:label,

        prefixIcon:Icon(

          icon,

          color:const Color(0xffBFA58A),

        ),


        filled:true,

        fillColor:Colors.white,


        border:OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(15),

          borderSide:BorderSide.none,

        ),

      ),

    );


  }


}