import 'package:flutter/material.dart';
import 'package:parent_app/features/children/data/models/child_model.dart';


class EditChildScreen extends StatefulWidget {

  final ChildModel child;


  const EditChildScreen({
    super.key,
    required this.child,
  });


  @override
  State<EditChildScreen> createState() =>
      _EditChildScreenState();

}



class _EditChildScreenState extends State<EditChildScreen> {


  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController schoolController;
  late TextEditingController gradeController;



  @override
  void initState() {

    super.initState();


    nameController =
        TextEditingController(
          text: widget.child.name,
        );


    ageController =
        TextEditingController(
          text: widget.child.age.toString(),
        );


    schoolController =
        TextEditingController(
          text: widget.child.school,
        );


    gradeController =
        TextEditingController(
          text: widget.child.grade,
        );

  }



  @override
  Widget build(BuildContext context) {


    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,

        title: const Text(

          "Edit Child",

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

              backgroundColor:
              Color(0xffE9DDCF),

              child: Icon(

                Icons.child_care,

                size:55,

                color:Color(0xff8B7565),

              ),

            ),



            const SizedBox(height:30),



            inputField(
              nameController,
              "Child Name",
              Icons.person,
            ),


            const SizedBox(height:15),


            inputField(
              ageController,
              "Age",
              Icons.cake,
            ),


            const SizedBox(height:15),


            inputField(
              schoolController,
              "School",
              Icons.school,
            ),


            const SizedBox(height:15),


            inputField(
              gradeController,
              "Grade",
              Icons.class_,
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
                        "Child updated successfully"
                      ),

                    ),

                  );


                  Navigator.pop(context);


                },


                child:const Text(

                  "Save Changes",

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





  Widget inputField(

      TextEditingController controller,

      String label,

      IconData icon,

      ){

    return TextField(

      controller:controller,

      decoration:InputDecoration(

        labelText:label,

        prefixIcon:Icon(

          icon,

          color:
          const Color(0xffBFA58A),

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