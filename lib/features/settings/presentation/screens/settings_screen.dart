import 'package:flutter/material.dart';
import 'package:parent_app/features/auth/presentation/logout.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [

          settingTile(
            icon: Icons.person,
            title: "Account",
          ),

          settingTile(
            icon: Icons.lock,
            title: "Change Password",
          ),

          settingTile(
            icon: Icons.language,
            title: "Language",
          ),

          settingTile(
            icon: Icons.notifications,
            title: "Notifications",
          ),

          settingTile(
            icon: Icons.help,
            title: "Help & Support",
          ),

          settingTile(
            icon: Icons.info,
            title: "About",
          ),

          const SizedBox(height: 30),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(double.infinity, 55),
            ),
            onPressed: () => logout(context),
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
            ),
            label: const Text(
              "Logout",
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget settingTile({
    required IconData icon,
    required String title,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xffE9DDCF),
          child: Icon(
            icon,
            color: const Color(0xff8B7565),
          ),
        ),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
      ),
    );
  }
}