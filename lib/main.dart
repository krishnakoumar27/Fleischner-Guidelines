import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(const FleischnerApp());

class FleischnerApp extends StatelessWidget {
  const FleischnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blueGrey,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// --- 1. SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => const QuestionnairePage()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.biotech, size: 80, color: Colors.blue), // Placeholder for Institute Logo
            const SizedBox(height: 20),
            const Text("Fleischner Guidelines", 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Text("Institute of Radiology", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            const Text("Welcome, Doctor", style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}

// --- 2. QUESTIONNAIRE PAGE ---
class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  int step = 1;
  
  // State Variables
  String? noduleCount; // "Solitary" or "Multiple"
  String? noduleType;  // "Solid" or "Subsolid"
  String? riskLevel;   // "Low" or "High"
  
  final TextEditingController _longAxis = TextEditingController(text: "0");
  final TextEditingController _shortAxis = TextEditingController(text: "0");
  double meanDiameter = 0.0;

  void calculateMean() {
    double long = double.tryParse(_longAxis.text) ?? 0;
    double short = double.tryParse(_shortAxis.text) ?? 0;
    setState(() {
      meanDiameter = (long + short) / 2;
    });
  }

  String getRecommendation() {
    if (noduleType == "Solid" && riskLevel == "Low") {
      if (meanDiameter < 6) return "No routine follow-up required.";
      if (meanDiameter <= 8) return "CT at 6–12 months, then consider CT at 18–24 months.";
      return "CT at 3 months, PET/CT, or tissue sampling.";
    }
    return "Please consult full Fleischner table for specific complex subsolid cases.";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nodule Assessment")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter nodule characteristics to receive evidence-based follow-up recommendations",
                style: TextStyle(color: Colors.grey)),
            const Divider(height: 30),

            // STEP 1: Number of Nodules
            if (step >= 1) ...[
              const Text("Step 1: Number of Nodules", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Text("How many nodules have you identified?"),
              RadioListTile(
                title: const Text("Solitary Nodule"),
                subtitle: const Text("Single pulmonary nodule detected"),
                value: "Solitary", groupValue: noduleCount,
                onChanged: (val) => setState(() { noduleCount = val; step = 2; }),
              ),
              RadioListTile(
                title: const Text("Multiple Nodules"),
                subtitle: const Text("Two or more pulmonary nodules detected"),
                value: "Multiple", groupValue: noduleCount,
                onChanged: (val) => setState(() { noduleCount = val; step = 2; }),
              ),
            ],

            // STEP 2: Nodule Type
            if (step >= 2 && noduleCount == "Solitary") ...[
              const SizedBox(height: 20),
              const Text("Step 2: Nodule Type", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Text("What is the composition of the nodule?"),
              RadioListTile(
                title: const Text("Solid"),
                subtitle: const Text("Completely obscures lung parenchyma"),
                value: "Solid", groupValue: noduleType,
                onChanged: (val) => setState(() { noduleType = val; step = 3; }),
              ),
              RadioListTile(
                title: const Text("Subsolid"),
                subtitle: const Text("Part-solid or pure ground-glass opacity"),
                value: "Subsolid", groupValue: noduleType,
                onChanged: (val) => setState(() { noduleType = val; step = 3; }),
              ),
            ],

            // STEP 3: Risk Assessment
            if (step >= 3 && noduleType == "Solid") ...[
              const SizedBox(height: 20),
              const Text("Step 3: Clinical Risk Assessment", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Text("What is the patient's risk level for malignancy?"),
              RadioListTile(
                title: const Text("Low Risk"),
                subtitle: const Text("Minimal smoking history, no other risk factors."),
                value: "Low", groupValue: riskLevel,
                onChanged: (val) => setState(() { riskLevel = val; step = 4; }),
              ),
              RadioListTile(
                title: const Text("High Risk"),
                subtitle: const Text("Smoker, family history (>5% cancer risk)"),
                value: "High", groupValue: riskLevel,
                onChanged: (val) => setState(() { riskLevel = val; step = 4; }),
              ),
            ],

            // STEP 4: Measurements
            if (step >= 4) ...[
              const SizedBox(height: 20),
              const Text("Step 4: Nodule Measurements", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextField(
                controller: _longAxis,
                decoration: const InputDecoration(labelText: "Long-axis diameter (mm)"),
                keyboardType: TextInputType.number,
                onChanged: (_) => calculateMean(),
              ),
              TextField(
                controller: _shortAxis,
                decoration: const InputDecoration(labelText: "Short-axis diameter (mm)"),
                keyboardType: TextInputType.number,
                onChanged: (_) => calculateMean(),
              ),
              const SizedBox(height: 10),
              Text("Mean Diameter: ${meanDiameter.toStringAsFixed(2)} mm", 
                   style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Recommendation"),
                        content: Text(getRecommendation()),
                        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Close"))],
                      ),
                    );
                  },
                  child: const Text("Calculate Recommendation"),
                ),
              )
            ],
          ],
        ),
      ),
    );
  }
}