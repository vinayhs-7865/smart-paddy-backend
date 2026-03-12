import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  final ref = FirebaseDatabase.instance.ref("PredictionHistory");

  List historyList = [];

  @override
  void initState() {
    super.initState();

    ref.onValue.listen((event) {

      final data = event.snapshot.value;

      if (data != null) {

        Map map = data as Map;

        List temp = [];

        map.forEach((key, value) {
          temp.add(value);
        });

        setState(() {
          historyList = temp.reversed.toList();
        });

      }

    });
  }

  void clearHistory() async {

    await ref.remove();

    setState(() {
      historyList.clear();
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Prediction History"),
      ),

      body: historyList.isEmpty
          ? const Center(
              child: Text(
                "No Prediction History",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(

              itemCount: historyList.length,

              itemBuilder: (context, index) {

                final item = historyList[index];

                return Card(

                  margin: const EdgeInsets.all(10),

                  child: ListTile(

                    leading: Icon(
                      item["liters_required"] > 0
                          ? Icons.water_drop
                          : Icons.check_circle,
                      color: item["liters_required"] > 0
                          ? Colors.red
                          : Colors.green,
                    ),

                    title: Text(item["recommendation"]),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Text("Water: ${item["liters_required"]} L"),
                        Text("Temp: ${item["temperature"]} °C"),
                        Text("Soil: ${item["soil_moisture"]} %"),
                        Text("Date: ${item["timestamp"]}")

                      ],
                    ),

                  ),

                );

              },
            ),

      floatingActionButton: FloatingActionButton(

        onPressed: clearHistory,

        child: const Icon(Icons.delete),

      ),

    );
  }
}