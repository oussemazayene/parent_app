import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/home/data/drivers_data.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,


        title: const Text(
          "Parent App",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),


        actions: [

          IconButton(

            icon: const Icon(
              Icons.notifications_none,
              color: Color(0xff8B7565),
            ),

            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.notifications,
              );
            },

          )

        ],

      ),



      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,


          children: [

            const Text(

              "Hello Parent 👋",

              style: TextStyle(

                fontSize: 28,

                fontWeight: FontWeight.bold,

                color: Color(0xff6F5848),

              ),

            ),



            const SizedBox(height:5),



            const Text(

              "Find a safe driver for your child",

              style: TextStyle(

                color: Colors.grey,

                fontSize:16,

              ),

            ),



            const SizedBox(height:25),



            Container(

              height:150,

              width:double.infinity,


              decoration:BoxDecoration(

                color:const Color(0xffE9DDCF),

                borderRadius:BorderRadius.circular(20),

              ),


              child:Column(

                mainAxisAlignment:MainAxisAlignment.center,


                children:[


                  const Icon(

                    Icons.search,

                    size:45,

                    color:Color(0xff8B7565),

                  ),



                  const SizedBox(height:10),



                  ElevatedButton(

                    style:ElevatedButton.styleFrom(

                      backgroundColor:
                      const Color(0xffBFA58A),

                    ),


                    onPressed:(){

                      Navigator.pushNamed(

                        context,

                        AppRoutes.search,

                      );

                    },


                    child:const Text(

                      "Search Available Drivers",

                      style:TextStyle(

                        color:Colors.white,

                      ),

                    ),

                  )


                ],

              ),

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

              children: drivers.map((driver){

                return driverCard(

                  context,

                  driver,

                );

              }).toList(),

            ),




            const SizedBox(height:30),




            const Text(

              "Driver Location",

              style:TextStyle(

                fontSize:22,

                fontWeight:FontWeight.bold,

                color:Color(0xff6F5848),

              ),

            ),




            const SizedBox(height:15),




            Container(

              height:220,

              width:double.infinity,


              decoration:BoxDecoration(

                color:Colors.grey.shade300,

                borderRadius:BorderRadius.circular(20),

              ),



              child:const Center(

                child:Column(

                  mainAxisAlignment:
                  MainAxisAlignment.center,


                  children:[


                    Icon(

                      Icons.map,

                      size:50,

                      color:Color(0xff8B7565),

                    ),



                    SizedBox(height:10),



                    Text(

                      "Map will be integrated here",

                      style:TextStyle(

                        color:Colors.grey,

                      ),

                    )

                  ],

                ),

              ),

            )

          ],

        ),

      ),



      bottomNavigationBar:BottomNavigationBar(


        currentIndex:0,


        selectedItemColor:
        const Color(0xffBFA58A),


        unselectedItemColor:
        Colors.grey,



        onTap:(index){


          if(index==1){

            Navigator.pushNamed(

              context,

              AppRoutes.booking,

            );

          }
          if(index == 2){

            Navigator.pushNamed(
              context,
              AppRoutes.children,
            );

          }
          if (index == 3) {
            Navigator.pushNamed(context, AppRoutes.profile);
          }


        },



        items:const[


          BottomNavigationBarItem(

            icon:Icon(Icons.home),

            label:"Home",

          ),



          BottomNavigationBarItem(

            icon:Icon(Icons.calendar_month),

            label:"Bookings",

          ),



          BottomNavigationBarItem(

            icon:Icon(Icons.child_care),

            label:"Children",

          ),



          BottomNavigationBarItem(

            icon:Icon(Icons.person),

            label:"Profile",

          ),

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

        borderRadius:BorderRadius.circular(18),

      ),



      child:Row(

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

                    fontSize:17,

                    fontWeight:FontWeight.bold,

                  ),

                ),



                Text(driver.car),



                Text(

                  "Available: ${driver.availableTime}",

                  style:const TextStyle(

                    color:Colors.grey,

                  ),

                )

              ],

            ),

          ),




          ElevatedButton(

            style:ElevatedButton.styleFrom(

              backgroundColor:
              const Color(0xffBFA58A),

            ),



            onPressed:(){


              Navigator.pushNamed(

                context,

                AppRoutes.driverDetails,

                arguments:driver,

              );


            },


            child:const Text(

              "Book",

              style:TextStyle(

                color:Colors.white,

              ),

            ),

          )


        ],

      ),

    );


  }

}