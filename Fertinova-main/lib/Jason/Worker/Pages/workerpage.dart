import 'package:fertinova/Jason/Worker/Pages/Workerdetails.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Workerpage extends StatefulWidget {
  const Workerpage({super.key});

  @override
  State<Workerpage> createState() => _WorkerpageState();
}

class _WorkerpageState extends State<Workerpage> {
  List workers = [];
  bool isLoading = true;

  // 📥 Fetch Workers (operator only)
  Future<void> fetchWorkers() async {
    setState(() {
      isLoading = true;
    });

    final data = await Supabase.instance.client
        .from('workers')
        .select()
        .eq('role', 'operator'); // 👈 فلترة

    setState(() {
      workers = data;
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchWorkers(); // 👈 أول ما الصفحة تفتح
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,

      // 🟦 AppBar
      appBar: AppBar(
        title: const Text("Workers Page"),
        centerTitle: true,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
      ),

      // 🟩 Body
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
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                // 🔍 Search Bar (UI بس دلوقتي)
                TextField(
                  decoration: InputDecoration(
                    hintText: "Search worker...",
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).cardColor
                        : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // 📦 Content
                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : workers.isEmpty
                      ? const Center(child: Text("No workers found"))
                      : ListView.builder(
                          itemCount: workers.length,
                          itemBuilder: (context, index) {
                            final worker = workers[index];

                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              margin: const EdgeInsets.only(bottom: 12),

                              child: ListTile(
                                contentPadding: const EdgeInsets.all(15),

                                // 👤 Icon
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).appBarTheme.backgroundColor,
                                  child: Text(
                                    worker['name'] != null
                                        ? worker['name'][0].toUpperCase()
                                        : "W",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),

                                // 📄 Info
                                title: Text(
                                  worker['name'] ?? "No Name",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(worker['job'] ?? "No Job"),

                                // ➡️ Arrow
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 18,
                                ),

                                // 👇 Open Details + Refresh after back
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          WorkerDetails(worker: worker),
                                    ),
                                  );

                                  fetchWorkers(); // 🔄 تحديث
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      // ➕ Add Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: isDark ? Theme.of(context).primaryColor : Colors.white,
        child: Icon(
          Icons.add,
          color: isDark ? Colors.white : const Color(0xFF35424A),
        ),
        onPressed: () {
          // TODO: افتحي صفحة Add Worker
        },
      ),
    );
  }
}

/*import 'package:flutter/material.dart';

class Workerpage extends StatelessWidget {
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
              "worker Page",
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
