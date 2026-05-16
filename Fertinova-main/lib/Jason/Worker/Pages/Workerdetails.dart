import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WorkerDetails extends StatefulWidget {
  final Map worker;

  const WorkerDetails({super.key, required this.worker});

  @override
  State<WorkerDetails> createState() => _WorkerDetailsState();
}

class _WorkerDetailsState extends State<WorkerDetails> {
  late Map worker;

  @override
  void initState() {
    super.initState();
    worker = widget.worker;
  }

  // 🗑️ Delete Worker
  Future<void> deleteWorker() async {
    await Supabase.instance.client
        .from('workers')
        .delete()
        .eq('id', worker['id']);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(worker['name'] ?? "Worker Details"),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),

      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 👤 Name
                Text("Name: ${worker['name']}", style: TextStyle(fontSize: 18)),

                SizedBox(height: 10),

                // 🧑‍🔧 Job
                Text("Job: ${worker['job']}", style: TextStyle(fontSize: 18)),

                SizedBox(height: 10),

                // 📞 Phone
                Text(
                  "Phone: ${worker['phone'] ?? 'No phone'}",
                  style: TextStyle(fontSize: 18),
                ),

                SizedBox(height: 30),

                // ✏️ Edit Button
                ElevatedButton.icon(
                  onPressed: () {
                    // هتعملي صفحة Edit Worker هنا
                  },
                  icon: Icon(Icons.edit),
                  label: Text("Edit"),
                ),

                SizedBox(height: 10),

                // 🗑️ Delete Button
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: deleteWorker,
                  icon: Icon(Icons.delete),
                  label: Text("Delete"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/*import 'package:flutter/material.dart';

class WorkerDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 255, 255, 255),
        title: Image.asset("images/fertinova3.png", width: 40),
        centerTitle: true,

        /*  actions: [
          IconButton(
            icon: const Icon(
              Icons.menu,
              color: Color.fromARGB(255, 53, 66, 74),
            ),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
        ],*/
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "worker details",
              style: TextStyle(
                fontSize: 48,
                color: Color.fromARGB(255, 133, 176, 133),
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}*/
