import 'package:flutter/material.dart';

class DriverReviewsScreen extends StatelessWidget {
  const DriverReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reviews = [
      {
        "name": "Sarah",
        "rating": 5,
        "comment":
            "Excellent driver. Always on time and very kind with children.",
      },
      {
        "name": "Mohamed",
        "rating": 4,
        "comment":
            "Very professional and careful during the trip.",
      },
      {
        "name": "Amira",
        "rating": 5,
        "comment":
            "Highly recommended. My daughter feels very safe with him.",
      },
      {
        "name": "Youssef",
        "rating": 5,
        "comment":
            "Friendly driver and clean vehicle.",
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Driver Reviews",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),

            child: const Column(
              children: [

                CircleAvatar(
                  radius: 40,
                  backgroundColor: Color(0xffE9DDCF),
                  child: Icon(
                    Icons.person,
                    size: 45,
                    color: Color(0xff8B7565),
                  ),
                ),

                SizedBox(height: 15),

                Text(
                  "Ahmed Ben Ali",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "⭐ 4.9 (125 Reviews)",
                  style: TextStyle(
                    fontSize: 17,
                    color: Color(0xff8B7565),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            "Parents Reviews",
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xff6F5848),
            ),
          ),

          const SizedBox(height: 20),

          ...reviews.map(
            (review) => reviewCard(
              review["name"] as String,
              review["rating"] as int,
              review["comment"] as String,
            ),
          ),
        ],
      ),
    );
  }

  static Widget reviewCard(
    String name,
    int rating,
    String comment,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [

              const CircleAvatar(
                backgroundColor: Color(0xffE9DDCF),
                child: Icon(
                  Icons.person,
                  color: Color(0xff8B7565),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),

              Row(
                children: List.generate(
                  rating,
                  (index) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            comment,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}