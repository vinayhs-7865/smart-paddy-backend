import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {

  final landController = TextEditingController();

  DateTime? plantingDate;
  bool loading = false;

  void predictIrrigation() async {

    if (landController.text.isEmpty || plantingDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter all details")),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final position = await LocationService.getLocation();

      final result = await ApiService.predict(
        position.latitude,
        position.longitude,
        double.parse(landController.text),
        plantingDate!.toIso8601String().split("T")[0],
      );

      setState(() {
        loading = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: result),
        ),
      );

    } catch (e) {

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Irrigation Prediction"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(
              "Enter Farm Details",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: landController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Land Size (Acres)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () async {

                DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (picked != null) {
                  setState(() {
                    plantingDate = picked;
                  });
                }
              },

              child: const Text("Select Planting Date"),
            ),

            const SizedBox(height: 15),

            if (plantingDate != null)
              Text(
                "Selected Date: ${plantingDate!.toLocal().toString().split(' ')[0]}",
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500),
              ),

            const SizedBox(height: 40),

            Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: predictIrrigation,
                      child: const Text("Predict Irrigation"),
                    ),
            )

          ],
        ),
      ),
    );
  }
}