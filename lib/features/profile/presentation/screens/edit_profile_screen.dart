import 'package:flutter/material.dart';
import 'package:parent_app/core/network/api_client.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/profile/data/models/user_model.dart';
import 'package:parent_app/features/profile/data/profile_repository.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController nameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController cityController = TextEditingController();

  final profileRepository = ProfileRepository();

  bool loaded = false;

  bool loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    // The profile screen passes the current user.
    final user = ModalRoute.of(context)?.settings.arguments as UserModel?;
    if (user != null) {
      fill(user);
    } else {
      profileRepository.getMe().then((u) {
        if (mounted) fill(u);
      }).catchError((_) {});
    }
  }

  void fill(UserModel user) {
    nameController.text = user.fullName;
    emailController.text = user.email;
    phoneController.text = user.phone;
    cityController.text = user.city;
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    cityController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (nameController.text.trim().isEmpty || !emailController.text.contains('@')) {
      showMessage(context, "Please enter your name and a valid email");
      return;
    }

    setState(() => loading = true);

    try {
      await profileRepository.update(
        fullName: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        city: cityController.text,
      );
      if (!mounted) return;
      showMessage(context, "Profile updated successfully");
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
          "Edit Profile",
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
              radius: 55,
              backgroundColor: Color(0xffE9DDCF),
              child: Icon(
                Icons.person,
                size: 60,
                color: Color(0xff8B7565),
              ),
            ),

            const SizedBox(height: 30),

            buildField(
              controller: nameController,
              label: "Full Name",
              icon: Icons.person,
            ),

            const SizedBox(height: 15),

            buildField(
              controller: emailController,
              label: "Email",
              icon: Icons.email,
            ),

            const SizedBox(height: 15),

            buildField(
              controller: phoneController,
              label: "Phone",
              icon: Icons.phone,
            ),

            const SizedBox(height: 15),

            buildField(
              controller: cityController,
              label: "City",
              icon: Icons.location_city,
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xffBFA58A),
                ),
                onPressed: loading ? null : save,
                child: Text(
                  loading ? "Saving..." : "Save Changes",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        labelText: label,
        prefixIcon: Icon(
          icon,
          color: const Color(0xffBFA58A),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}