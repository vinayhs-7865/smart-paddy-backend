import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  final DatabaseReference dbRef =
      FirebaseDatabase.instance.ref("SmartPaddy");

  double temperature = 0;
  double humidity = 0;
  double soil = 0;

  double animatedSoil = 0;

  List<double> tempHistory = [];
  List<double> humHistory = [];
  List<double> soilHistory = [];

  @override
  void initState() {
    super.initState();

    dbRef.onValue.listen((event) {

      if (event.snapshot.value == null) return;

      final data = Map<String, dynamic>.from(event.snapshot.value as Map);

      setState(() {

        temperature = (data["temperature"] ?? 0).toDouble();
        humidity = (data["humidity"] ?? 0).toDouble();
        soil = (data["soil"] ?? 0).toDouble();
        soil = soil.clamp(0, 100);

        // Smooth animation
        animatedSoil = animatedSoil + (soil - animatedSoil) * 0.15;

        tempHistory.add(temperature);
        humHistory.add(humidity);
        soilHistory.add(animatedSoil);

        if (tempHistory.length > 10) tempHistory.removeAt(0);
        if (humHistory.length > 10) humHistory.removeAt(0);
        if (soilHistory.length > 10) soilHistory.removeAt(0);

      });

    });
  }

  Widget sensorCard(String title, String value) {

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: ListTile(
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget buildChart(List<double> data, Color color) {

    if (data.isEmpty) {
      return const SizedBox(height: 200);
    }

    double minY = data.reduce((a, b) => a < b ? a : b);
    double maxY = data.reduce((a, b) => a > b ? a : b);

    return Container(
      height: 220,
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0,4),
          )
        ],
      ),

      child: LineChart(

        LineChartData(

          minY: minY - 2,
          maxY: maxY + 2,

          gridData: FlGridData(show: true),

          borderData: FlBorderData(
            show: true,
            border: Border.all(color: Colors.grey.shade300),
          ),

          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
          ),

          lineTouchData: LineTouchData(enabled: true),

          lineBarsData: [

            LineChartBarData(

              spots: data
                  .asMap()
                  .entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value))
                  .toList(),

              isCurved: true,
              color: color,
              barWidth: 4,

              dotData: FlDotData(show: false),

              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    color.withOpacity(0.4),
                    color.withOpacity(0.05)
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),

            )

          ],
        ),
      ),
    );
  }

  Widget buildSoilGauge() {

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0,4),
          )
        ],
      ),

      child: SfRadialGauge(

        axes: [

          RadialAxis(

            minimum: 0,
            maximum: 100,

            ranges: [

              GaugeRange(
                startValue: 0,
                endValue: 30,
                color: Colors.red,
              ),

              GaugeRange(
                startValue: 30,
                endValue: 70,
                color: Colors.orange,
              ),

              GaugeRange(
                startValue: 70,
                endValue: 100,
                color: Colors.green,
              ),

            ],

            pointers: [
              NeedlePointer(
                value: animatedSoil,
                enableAnimation: true,
                animationDuration: 500,
              )
            ],

            annotations: [

              GaugeAnnotation(
                widget: Text(
                  "${animatedSoil.toStringAsFixed(0)} %",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                angle: 90,
                positionFactor: 0.5,
              )

            ],

          )

        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Smart Paddy Dashboard"),
      ),

      body: SingleChildScrollView(

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              const Text(
                "Live Sensor Data",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              sensorCard(
                "Temperature",
                "${temperature.toStringAsFixed(1)} °C",
              ),

              sensorCard(
                "Humidity",
                "${humidity.toStringAsFixed(1)} %",
              ),

              sensorCard(
                "Soil Moisture",
                "${animatedSoil.toStringAsFixed(0)} %",
              ),

              const SizedBox(height: 30),

              const Text(
                "Soil Moisture Gauge",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              buildSoilGauge(),

              const SizedBox(height: 30),

              const Text(
                "Temperature Trend",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              buildChart(tempHistory, Colors.red),

              const SizedBox(height: 30),

              const Text(
                "Humidity Trend",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              buildChart(humHistory, Colors.blue),

              const SizedBox(height: 30),

              const Text(
                "Soil Moisture Trend",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              buildChart(soilHistory, Colors.green),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, "/input");
                  },
                  child: const Text("Predict Irrigation"),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, "/history");
                  },
                  child: const Text("View Prediction History"),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}