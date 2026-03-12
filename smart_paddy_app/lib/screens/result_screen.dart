import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ResultScreen extends StatelessWidget {

  final Map result;

  const ResultScreen({super.key, required this.result});

  void saveHistory() {

    final ref = FirebaseDatabase.instance.ref("PredictionHistory");

    ref.push().set({
      "temperature": result["temperature"],
      "humidity": result["humidity"],
      "soil_moisture": result["soil_moisture"],
      "rain_expected": result["rain_expected"],
      "liters_required": result["liters_required"],
      "recommendation": result["recommendation"],
      "timestamp": DateTime.now().toString()
    });

  }

  @override
  Widget build(BuildContext context) {

    // Save prediction to history
    saveHistory();

    bool waterRequired = result["water_required"] ?? false;

    Color statusColor = waterRequired ? Colors.red : Colors.green;
    IconData statusIcon =
        waterRequired ? Icons.water_drop : Icons.check_circle;

    String rainExpected =
        (result["rain_expected"] == true || result["rain_expected"] == 1)
            ? "YES"
            : "NO";

    double temperature = (result["temperature"] ?? 0).toDouble();
    double humidity = (result["humidity"] ?? 0).toDouble();
    double soil = (result["soil_moisture"] ?? 0).toDouble();
    int liters = result["liters_required"] ?? 0;

    return Scaffold(

      appBar: AppBar(
        title: const Text("Irrigation Result"),
      ),

      body: SingleChildScrollView(

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Center(
                child: Column(
                  children: [

                    Icon(
                      statusIcon,
                      color: statusColor,
                      size: 80,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      waterRequired
                          ? "Irrigation Required"
                          : "No Irrigation Needed",
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: statusColor),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.thermostat),
                  title: const Text("Temperature"),
                  subtitle: Text("${temperature.toStringAsFixed(1)} °C"),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.water),
                  title: const Text("Humidity"),
                  subtitle: Text("${humidity.toStringAsFixed(1)} %"),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.grass),
                  title: const Text("Soil Moisture"),
                  subtitle: Text("${soil.toStringAsFixed(0)} %"),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.cloud),
                  title: const Text("Rain Expected"),
                  subtitle: Text(rainExpected),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.opacity),
                  title: const Text("Water Required"),
                  subtitle: Text("$liters Liters"),
                ),
              ),

              const SizedBox(height: 20),

              Card(
                color: Colors.green.shade100,
                child: ListTile(
                  title: const Text(
                    "Recommendation",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    result["recommendation"] ?? "No recommendation",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(

                  icon: const Icon(Icons.arrow_back),

                  label: const Text("Back to Dashboard"),

                  onPressed: () {

                    Navigator.pop(context);

                  },
                ),
              ),

              const SizedBox(height: 20)

            ],
          ),
        ),
      ),
    );
  }
}