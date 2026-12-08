import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/home/data/models/driver_model.dart';


class DriverDetailsScreen extends StatelessWidget {

  const DriverDetailsScreen({super.key});


  @override
  Widget build(BuildContext context) {


    final driver =
        ModalRoute.of(context)?.settings.arguments as DriverModel?;


    if (driver == null) {

      return const Scaffold(

        body: Center(

          child: Text(

            "Driver information not found",

            style: TextStyle(

              fontSize: 18,

            ),

          ),

        ),

      );

    }



    return Scaffold(

      backgroundColor: const Color(0xffF8F3ED),


      appBar: AppBar(

        backgroundColor: Colors.transparent,

        elevation: 0,


        iconTheme: const IconThemeData(

          color: Color(0xff6F5848),

        ),


        title: const Text(

          "Driver Details",

          style: TextStyle(

            color: Color(0xff6F5848),

            fontWeight: FontWeight.bold,

          ),

        ),

      ),



      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),


        child: Column(

          children: [


            const CircleAvatar(

              radius:55,

              backgroundColor: Color(0xffE9DDCF),


              child: Icon(

                Icons.person,

                size:60,

                color:Color(0xff8B7565),

              ),

            ),



            const SizedBox(height:15),



            Text(

              driver.name,

              style:const TextStyle(

                fontSize:26,

                fontWeight:FontWeight.bold,

                color:Color(0xff6F5848),

              ),

            ),



            const SizedBox(height:5),



            const Text(

              "Professional School Driver",

              style:TextStyle(

                color:Colors.grey,

              ),

            ),



            const SizedBox(height:15),



            Text(

              "⭐ ${driver.rating}",

              style:const TextStyle(

                fontSize:18,

                fontWeight:FontWeight.bold,

              ),

            ),

            TextButton(

              onPressed:(){

                Navigator.pushNamed(
                  context,
                  AppRoutes.driverReviews,
                  arguments: driver,
                );

              },

              child:Text(
                "See ${driver.reviewsCount} reviews",
                style:const TextStyle(
                  color:Color(0xff8B7565),
                ),
              ),

            ),



            const SizedBox(height:30),



            infoCard(

              Icons.directions_car,

              "Car",

              driver.car,

            ),



            infoCard(

              Icons.phone,

              "Phone",

              driver.phone,

            ),



            infoCard(

              Icons.attach_money,

              "Price",

              driver.price,

            ),



            infoCard(

              Icons.location_on,

              "City",

              driver.city,

            ),

            infoCard(
              Icons.access_time,
              "Working Hours",
              driver.availableTime,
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



                onPressed:(){


                  Navigator.pushNamed(

                    context,

                    AppRoutes.bookingDetails,

                    arguments: driver,

                  );


                },



                child:const Text(

                  "Book Now",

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






  Widget infoCard(

      IconData icon,

      String title,

      String value,

      ){


    return Container(

      margin:
      const EdgeInsets.only(bottom:15),


      padding:
      const EdgeInsets.all(18),



      decoration:BoxDecoration(

        color:Colors.white,

        borderRadius:
        BorderRadius.circular(18),

      ),



      child:Row(

        children:[



          CircleAvatar(

            backgroundColor:
            const Color(0xffE9DDCF),


            child:Icon(

              icon,

              color:
              const Color(0xff8B7565),

            ),

          ),



          const SizedBox(width:15),



          Expanded(

            child:Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,


              children:[



                Text(

                  title,

                  style:
                  const TextStyle(

                    color:Colors.grey,

                  ),

                ),



                Text(

                  value,

                  style:
                  const TextStyle(

                    fontWeight:
                    FontWeight.bold,

                    fontSize:17,

                  ),

                ),


              ],

            ),

          )


        ],

      ),

    );

  }


}