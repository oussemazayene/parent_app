import 'package:flutter/material.dart';
import 'package:parent_app/app/routes.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/children/data/children_repository.dart';
import 'package:parent_app/features/children/data/models/child_model.dart';

class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  final childrenRepository = ChildrenRepository();

  late Future<List<ChildModel>> childrenFuture;

  @override
  void initState() {
    super.initState();
    childrenFuture = childrenRepository.getChildren();
  }

  void reload() {
    setState(() {
      childrenFuture = childrenRepository.getChildren();
    });
  }

  /// Opens the add/edit screen and reloads the list if something changed.
  Future<void> openForm(String route, {ChildModel? child}) async {
    final changed = await Navigator.pushNamed(context, route, arguments: child);
    if (changed == true && mounted) reload();
  }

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
        onPressed: () => openForm(AppRoutes.addChild),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
      body: FutureBuilder<List<ChildModel>>(
        future: childrenFuture,
        builder: (context, snapshot) {
          return AsyncView<List<ChildModel>>(
            snapshot: snapshot,
            onRetry: reload,
            builder: (children) {
              if (children.isEmpty) {
                return const Center(
                  child: Text(
                    "No children yet.\nTap + to add your first child.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: children.length,
                itemBuilder: (context, index) {
                  return childCard(
                    context,
                    children[index],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget childCard(
    BuildContext context,
    ChildModel child,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xffE9DDCF),
            child: Icon(
              Icons.child_care,
              color: Color(0xff8B7565),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Age: ${child.age}",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                Text(
                  child.school,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
                Text(
                  child.grade,
                  style: const TextStyle(
                    color: Colors.grey,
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
            onPressed: () => openForm(AppRoutes.editChild, child: child),
          )
        ],
      ),
    );
  }
}
