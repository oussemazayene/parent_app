import 'package:flutter/material.dart';
import 'package:parent_app/features/children/data/children_data.dart';
import 'package:parent_app/features/children/data/models/child_model.dart';


class ChildrenScreen extends StatelessWidget {

  const ChildrenScreen({super.key});


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,

        title: const Text(

          "My Children",

          style: TextStyle(

            color: Color(0xff6F5848),

            fontWeight: FontWeight.bold,

          ),

        ),

        centerTitle: true,

        iconTheme: const IconThemeData(

          color: Color(0xff6F5848),

        ),

      ),



      floatingActionButton: FloatingActionButton(

        backgroundColor: const Color(0xffBFA58A),


        onPressed: () {

          Navigator.pushNamed(

            context,

            "/add-child",

          );

        },


        child: const Icon(

          Icons.add,

          color: Colors.white,

        ),

      ),




      body: ListView.builder(

        padding: const EdgeInsets.all(20),


        itemCount: children.length,


        itemBuilder: (context,index){


          return childCard(

            context,

            children[index],

          );


        },

      ),

    );

  }







  Widget childCard(

      BuildContext context,

      ChildModel child,

      ){


    return Container(


      margin: const EdgeInsets.only(bottom:15),


      padding: const EdgeInsets.all(18),



      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

      ),




      child: Row(


        children:[



          const CircleAvatar(

            radius:30,

            backgroundColor:
            Color(0xffE9DDCF),


            child: Icon(

              Icons.child_care,

              color: Color(0xff8B7565),

            ),

          ),





          const SizedBox(width:15),





          Expanded(

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,


              children:[



                Text(

                  child.name,

                  style: const TextStyle(

                    fontSize:18,

                    fontWeight:
                    FontWeight.bold,

                  ),

                ),





                Text(

                  "Age: ${child.age}",

                  style: const TextStyle(

                    color:Colors.grey,

                  ),

                ),





                Text(

                  child.school,

                  style: const TextStyle(

                    color:Colors.grey,

                  ),

                ),





                Text(

                  child.grade,

                  style: const TextStyle(

                    color:Colors.grey,

                  ),

                ),


              ],


            ),

          ),





          IconButton(


            icon: const Icon(

              Icons.edit,

              color: Color(0xffBFA58A),

            ),





            onPressed: () {


              Navigator.pushNamed(

                context,

                "/edit-child",

                arguments: child,

              );


            },

          )


        ],

      ),


    );


  }


}