import 'package:flutter/material.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/children/data/children_repository.dart';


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

  final childrenRepository = ChildrenRepository();

  bool loading = false;


  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    schoolController.dispose();
    gradeController.dispose();
    super.dispose();
  }


  Future<void> save() async {

    final age = int.tryParse(ageController.text.trim());

    if (nameController.text.trim().isEmpty ||
        schoolController.text.trim().isEmpty ||
        gradeController.text.trim().isEmpty ||
        age == null) {
      showMessage(context, "Please fill all fields (age must be a number)");
      return;
    }

    setState(() => loading = true);

    try {

      await childrenRepository.addChild(
        name: nameController.text,
        age: age,
        school: schoolController.text,
        grade: gradeController.text,
      );

      if (!mounted) return;

      showMessage(context, "Child added successfully");

      Navigator.pop(context, true);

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


                onPressed: loading ? null : save,

                child:Text(

                  loading ? "Saving..." : "Save Child",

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