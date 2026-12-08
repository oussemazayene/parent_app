import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/auth/presentation/logout.dart';
import 'package:parent_app/features/children/data/children_repository.dart';
import 'package:parent_app/features/profile/data/models/user_model.dart';
import 'package:parent_app/features/profile/data/profile_repository.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  final profileRepository = ProfileRepository();
  final childrenRepository = ChildrenRepository();

  late Future<UserModel> userFuture;
  int? childrenCount;

  @override
  void initState() {
    super.initState();
    userFuture = profileRepository.getMe();
    loadChildrenCount();
  }

  void reload() {
    setState(() {
      userFuture = profileRepository.getMe();
    });
    loadChildrenCount();
  }

  void loadChildrenCount() {
    childrenRepository.getChildren().then((children) {
      if (mounted) setState(() => childrenCount = children.length);
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "My Profile",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: FutureBuilder<UserModel>(
        future: userFuture,
        builder: (context, snapshot) => AsyncView<UserModel>(
          snapshot: snapshot,
          onRetry: reload,
          builder: (user) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            const CircleAvatar(
              radius: 60,
              backgroundColor: Color(0xffE9DDCF),
              child: Icon(
                Icons.person,
                size: 70,
                color: Color(0xff8B7565),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              user.fullName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xff6F5848),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              user.email,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            profileTile(
              Icons.phone,
              "Phone",
              user.phone.isEmpty ? "-" : user.phone,
            ),

            profileTile(
              Icons.location_on,
              "City",
              user.city.isEmpty ? "-" : user.city,
            ),

            profileTile(
              Icons.child_care,
              "Children",
              childrenCount == null ? "..." : "$childrenCount ${childrenCount == 1 ? "Child" : "Children"}",
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffBFA58A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.editProfile,
                    arguments: user,
                  ).then((changed) {
                    if (changed == true && mounted) reload();
                  });
                },
                icon: const Icon(
                  Icons.edit,
                  color: Colors.white,
                ),
                label: const Text(
                  "Edit Profile",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff8B7565),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.settings,
                  );
                },
                icon: const Icon(
                  Icons.settings,
                  color: Colors.white,
                ),
                label: const Text(
                  "Settings",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Colors.red,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  logout(context);
                },
                icon: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),
                label: const Text(
                  "Logout",
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
        ),
      ),
    );
  }

  static Widget profileTile(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        children: [

          CircleAvatar(
            backgroundColor: const Color(0xffE9DDCF),
            child: Icon(
              icon,
              color: const Color(0xff8B7565),
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}