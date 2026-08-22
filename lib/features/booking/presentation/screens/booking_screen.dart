import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/features/booking/data/bookings_data.dart';
import 'package:parent_app/features/booking/data/models/booking_model.dart';


class BookingScreen extends StatelessWidget {

  const BookingScreen({super.key});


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

          "My Bookings",

          style: TextStyle(

            color: Color(0xff6F5848),

            fontWeight: FontWeight.bold,

          ),

        ),

        centerTitle: true,

      ),



      body: ListView.builder(

        padding: const EdgeInsets.all(20),

        itemCount: bookings.length,


        itemBuilder: (context,index){


          final booking = bookings[index];


          return bookingCard(

            context,

            booking,

          );


        },

      ),

    );

  }







  Widget bookingCard(

      BuildContext context,

      BookingModel booking,

      ){


    Color statusColor;



    switch(booking.status){


      case "Confirmed":

        statusColor = Colors.green;

        break;



      case "Pending":

        statusColor = Colors.orange;

        break;



      default:

        statusColor = Colors.blue;

    }





    return GestureDetector(

      onTap: (){


        Navigator.pushNamed(

          context,

          AppRoutes.bookingDetails,

          arguments: booking,

        );


      },



      child: Container(

        margin:
        const EdgeInsets.only(bottom:20),


        padding:
        const EdgeInsets.all(18),



        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
          BorderRadius.circular(20),

        ),



        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,


          children: [



            Row(

              children: [



                const CircleAvatar(

                  radius:28,

                  backgroundColor:
                  Color(0xffE9DDCF),


                  child: Icon(

                    Icons.person,

                    color:
                    Color(0xff8B7565),

                  ),

                ),




                const SizedBox(width:15),





                Expanded(

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,


                    children: [



                      Text(

                        booking.driverName,

                        style:
                        const TextStyle(

                          fontSize:18,

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),




                      Text(

                        booking.car,

                        style:
                        const TextStyle(

                          color:Colors.grey,

                        ),

                      ),



                    ],

                  ),

                ),




                const Icon(

                  Icons.arrow_forward_ios,

                  size:18,

                  color:
                  Color(0xffBFA58A),

                ),



              ],

            ),





            const SizedBox(height:20),






            Row(

              children: [


                const Icon(

                  Icons.calendar_today,

                  size:18,

                  color:
                  Color(0xff8B7565),

                ),



                const SizedBox(width:10),



                Text(

                  booking.date,

                ),



              ],

            ),





            const SizedBox(height:10),






            Row(

              children: [


                const Icon(

                  Icons.access_time,

                  size:18,

                  color:
                  Color(0xff8B7565),

                ),



                const SizedBox(width:10),



                Text(

                  booking.time,

                ),



              ],

            ),






            const SizedBox(height:15),





            Container(

              padding:
              const EdgeInsets.symmetric(

                horizontal:14,

                vertical:8,

              ),



              decoration:BoxDecoration(

                color:
                statusColor.withValues(alpha:0.15),


                borderRadius:
                BorderRadius.circular(30),

              ),



              child: Text(

                booking.status,


                style:TextStyle(

                  color:statusColor,

                  fontWeight:
                  FontWeight.bold,

                ),

              ),

            ),



          ],

        ),

      ),

    );

  }

}