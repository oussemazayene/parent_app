import 'package:flutter/material.dart';
import 'package:parent_app/features/home/data/drivers_data.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';
import 'package:parent_app/app/routes.dart';


class SearchScreen extends StatelessWidget {

  const SearchScreen({super.key});


  @override
  Widget build(BuildContext context) {


    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,

        iconTheme: const IconThemeData(
          color: Color(0xff6F5848),
        ),


        title: const Text(

          "Find a Driver",

          style: TextStyle(

            color: Color(0xff6F5848),

            fontWeight: FontWeight.bold,

          ),

        ),

      ),



      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),


        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,


          children: [


            const Text(

              "Where does your child go?",

              style: TextStyle(

                fontSize:24,

                fontWeight:FontWeight.bold,

                color:Color(0xff6F5848),

              ),

            ),



            const SizedBox(height:20),



            locationField(
              icon: Icons.home,
              text:"Pickup location",
            ),


            const SizedBox(height:15),


            locationField(
              icon: Icons.school,
              text:"School location",
            ),



            const SizedBox(height:20),



            Row(

              children: [


                Expanded(

                  child: dateBox(

                    icon:Icons.calendar_month,

                    text:"Date",

                  ),

                ),



                const SizedBox(width:15),



                Expanded(

                  child: dateBox(

                    icon:Icons.access_time,

                    text:"Time",

                  ),

                ),


              ],

            ),




            const SizedBox(height:30),




            const Text(

              "Available Drivers",

              style:TextStyle(

                fontSize:22,

                fontWeight:FontWeight.bold,

                color:Color(0xff6F5848),

              ),

            ),




            const SizedBox(height:15),



            Column(

              children: drivers.map(

                (driver)=>driverCard(

                  context,

                  driver,

                ),

              ).toList(),

            ),



          ],

        ),

      ),

    );

  }






  Widget locationField({

    required IconData icon,

    required String text,

  }){


    return Container(

      padding:const EdgeInsets.all(16),


      decoration:BoxDecoration(

        color:Colors.white,

        borderRadius:BorderRadius.circular(15),

      ),



      child:Row(

        children:[


          Icon(

            icon,

            color:const Color(0xffBFA58A),

          ),



          const SizedBox(width:15),



          Text(

            text,

            style:const TextStyle(

              color:Colors.grey,

              fontSize:16,

            ),

          )


        ],

      ),

    );

  }








  Widget dateBox({

    required IconData icon,

    required String text,

  }){


    return Container(

      padding:const EdgeInsets.all(15),


      decoration:BoxDecoration(

        color:Colors.white,

        borderRadius:BorderRadius.circular(15),

      ),



      child:Row(

        children:[


          Icon(

            icon,

            color:const Color(0xffBFA58A),

          ),



          const SizedBox(width:8),



          Text(text),


        ],

      ),

    );

  }










  Widget driverCard(

      BuildContext context,

      DriverModel driver,

      ){


    return Container(


      margin:const EdgeInsets.only(bottom:15),


      padding:const EdgeInsets.all(15),


      decoration:BoxDecoration(

        color:Colors.white,

        borderRadius:BorderRadius.circular(20),

      ),



      child:Column(

        children:[


          Row(

            children:[


              const CircleAvatar(

                radius:30,

                backgroundColor:
                Color(0xffE9DDCF),

                child:Icon(

                  Icons.person,

                  color:Color(0xff8B7565),

                ),

              ),



              const SizedBox(width:15),




              Expanded(

                child:Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,


                  children:[



                    Text(

                      driver.name,

                      style:const TextStyle(

                        fontWeight:
                        FontWeight.bold,

                        fontSize:17,

                      ),

                    ),



                    Text(driver.car),



                    Text(

                      "⭐ ${driver.rating}   Available ${driver.availableTime}",

                      style:const TextStyle(

                        color:Colors.grey,

                      ),

                    )


                  ],

                ),

              )


            ],

          ),




          const SizedBox(height:15),




          SizedBox(

            width:double.infinity,


            child:ElevatedButton(

              style:ElevatedButton.styleFrom(

                backgroundColor:
                const Color(0xffBFA58A),

              ),



              onPressed:(){


                Navigator.pushNamed(

                  context,

                  AppRoutes.driverDetails,

                  arguments: driver,

                );


              },



              child:const Text(

                "View Details",

                style:TextStyle(

                  color:Colors.white,

                ),

              ),

            ),

          )



        ],

      ),

    );

  }


}