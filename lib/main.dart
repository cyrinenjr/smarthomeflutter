import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      home: const PageAccueil(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// PAGE 1 : Page d'accueil
class PageAccueil extends StatelessWidget {
  const PageAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF42A5F5)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(51),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.home,
                      size: 100,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Smart Home',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Contrôlez votre maison\nintelligemment',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 60),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SmartHomePage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0D47A1),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 50,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      elevation: 5,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Commencer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== MODÈLE IA ====================

/// Classe représentant une recommandation IA
class IARecommendation {
  final String title;
  final String message;
  final String action;
  final IconData icon;
  final Color color;
  final int score;
  final String priority;
  final String value;

  IARecommendation({
    required this.title,
    required this.message,
    required this.action,
    required this.icon,
    required this.color,
    required this.score,
    required this.priority,
    required this.value,
  });
}

/// Moteur IA pour générer des recommandations intelligentes
class SmartHomeAI {
  // Base de connaissances des plages idéales
  static const Map<String, List<double>> idealRanges = {
    "temperature": [18.0, 25.0],
    "humidity": [40.0, 60.0],
    "gaz": [0, 200],
  };

  // Messages personnalisés par catégorie et niveau
  static const Map<String, Map<String, List<String>>> messageTemplates = {
    "temperature": {
      "very_high": [
        "🌡️ La température atteint des niveaux critiques. Le système IA recommande une action immédiate pour éviter les risques de coup de chaleur.",
        "🔥 Votre maison devient un four ! L'IA vous conseille d'activer la climatisation et de vous protéger de la chaleur.",
      ],
      "high": [
        "☀️ La chaleur s'installe. L'IA détecte une température élevée qui pourrait affecter votre confort.",
        "🌡️ Il fait chaud à l'intérieur. L'IA suggère d'ouvrir les fenêtres le soir et de fermer les volets le jour.",
      ],
      "ideal": [
        "✅ Température parfaite ! L'IA confirme que les conditions sont optimales pour votre bien-être.",
        "🌿 Votre environnement atteint l'équilibre thermique idéal. Continuez ainsi !",
      ],
      "low": [
        "❄️ L'IA détecte une baisse de température. Pensez à vous couvrir et à ajuster le chauffage.",
        "🍂 La fraîcheur s'installe. Une petite couverture ou un plaid pourrait vous réchauffer agréablement.",
      ],
      "very_low": [
        "🥶 Alerte froid ! L'IA recommande d'augmenter immédiatement le chauffage pour votre confort.",
        "⚠️ Risque d'hypothermie détecté. Le système IA vous conseille de vous couvrir chaudement.",
      ],
    },
    "humidity": {
      "very_high": [
        "💧 Humidité excessive détectée ! L'IA alerte sur un risque élevé de moisissures et d'acariens.",
        "🌧️ L'air est lourd et humide. Le système IA recommande d'activer un déshumidificateur d'urgence.",
      ],
      "high": [
        "💨 L'humidité est élevée. L'IA suggère d'aérer régulièrement pour éviter la condensation.",
        "🌫️ Votre maison a besoin d'air frais. Une ventilation de 15 minutes améliorera la situation.",
      ],
      "ideal": [
        "💚 Taux d'humidité optimal ! L'IA confirme un environnement parfait pour votre santé respiratoire.",
        "🌿 L'équilibre hygrométrique est atteint. Votre confort est maximal.",
      ],
      "low": [
        "🍃 L'air est légèrement sec. L'IA vous invite à vous hydrater plus souvent.",
        "💧 Un peu plus d'humidité serait bénéfique. Un humidificateur pourrait améliorer votre confort.",
      ],
      "very_low": [
        "🏜️ Air extrêmement sec ! L'IA recommande un humidificateur d'air pour protéger vos voies respiratoires.",
        "⚠️ Alerte sécheresse de l'air. Hydratez-vous abondamment et utilisez un humidificateur.",
      ],
    },
    "gaz": {
      "critical": [
        "🚨🚨🚨 DANGER CRITIQUE ! L'IA détecte une FUITE DE GAZ ! Évacuez immédiatement les lieux et appelez les secours.",
        "⚠️⚠️⚠️ URGENCE ABSOLUE ! Le système IA confirme une présence dangereuse de gaz. Quittez la zone sans attendre !",
      ],
      "very_high": [
        "⚠️ Qualité de l'air très dégradée. L'IA recommande une aération immédiate et prolongée.",
        "😷 Le niveau de pollution intérieure est élevé. Ouvrez grand les fenêtres pendant 30 minutes.",
      ],
      "high": [
        "🌬️ L'air est pollué. L'IA vous conseille d'aérer la pièce et de vérifier les sources de pollution.",
        "💨 Une bonne aération améliorerait significativement votre qualité d'air.",
      ],
      "medium": [
        "📊 Qualité de l'air modérée. L'IA suggère une petite aération pour renouveler l'air ambiant.",
        "🍃 Un peu d'air frais ne ferait pas de mal. Ouvrez les fenêtres 10 minutes.",
      ],
      "good": [
        "🍃🌿 EXCELLENT ! L'IA confirme que votre air est d'une qualité exceptionnelle.",
        "✅ L'air de votre maison est pur et sain. Continuez à maintenir cet environnement idéal.",
      ],
    },
    "obstacle": {
      "critical": [
        "🚨 DANGER IMMÉDIAT ! L'IA détecte un obstacle très proche. Risque de collision ou de chute !",
        "⚠️ ALERTE ROUGE ! Un obstacle bloque dangereusement le passage. Dégagez la zone d'urgence.",
      ],
      "high": [
        "📢 Attention ! Un obstacle à distance critique. L'IA recommande de vérifier et dégager le passage.",
        "⚠️ Obstacle détecté à proximité. Une vérification s'impose pour éviter un accident.",
      ],
      "medium": [
        "🔔 L'IA détecte un obstacle dans votre environnement. Pensez à dégager le passage.",
        "📌 Un objet bloque partiellement la zone. Un petit réaménagement serait bénéfique.",
      ],
      "clear": [
        "✅ Voie libre ! L'IA confirme qu'aucun obstacle ne bloque le passage. La zone est sécurisée.",
        "🌿 Environnement dégagé et sûr. Le système IA valide la sécurité de votre espace.",
      ],
    },
  };

  // Analyse IA pour générer la recommandation
  static IARecommendation analyzeTemperature(double temp) {
    String level;
    int score;
    Color color;
    IconData icon;

    if (temp > 35) {
      level = "very_high";
      score = 10;
      color = Colors.red.shade800;
      icon = Icons.whatshot;
    } else if (temp > 30) {
      level = "very_high";
      score = 25;
      color = Colors.red;
      icon = Icons.whatshot;
    } else if (temp > 25) {
      level = "high";
      score = 50;
      color = Colors.orange;
      icon = Icons.wb_sunny;
    } else if (temp >= 18 && temp <= 25) {
      level = "ideal";
      score = 100;
      color = Colors.green;
      icon = Icons.thumb_up;
    } else if (temp >= 15) {
      level = "low";
      score = 60;
      color = Colors.lightBlue;
      icon = Icons.ac_unit;
    } else if (temp >= 10) {
      level = "very_low";
      score = 35;
      color = Colors.blue;
      icon = Icons.ac_unit;
    } else {
      level = "very_low";
      score = 15;
      color = Colors.blue.shade800;
      icon = Icons.ac_unit;
    }

    String title = level == "ideal"
        ? "✅ Température idéale"
        : (level == "high"
              ? "🌡️ Température élevée"
              : (level == "very_high"
                    ? "🔥 Température critique"
                    : (level == "low"
                          ? "🍂 Température fraîche"
                          : "❄️ Température basse")));

    String message =
        messageTemplates["temperature"]![level]![Random().nextInt(2)];
    String action = level == "ideal"
        ? "😊 Profitez"
        : (level == "high" || level == "very_high"
              ? "❄️ Activer climatisation"
              : "🔥 Allumer chauffage");

    return IARecommendation(
      title: title,
      message: message,
      action: action,
      icon: icon,
      color: color,
      score: score,
      priority: score <= 25
          ? "critical"
          : (score <= 50 ? "high" : (score <= 75 ? "medium" : "good")),
      value: "${temp.toStringAsFixed(1)}°C",
    );
  }

  static IARecommendation analyzeHumidity(double hum) {
    String level;
    int score;
    Color color;
    IconData icon;

    if (hum > 80) {
      level = "very_high";
      score = 15;
      color = Colors.blue.shade800;
      icon = Icons.water_drop;
    } else if (hum > 70) {
      level = "very_high";
      score = 25;
      color = Colors.blue;
      icon = Icons.water_drop;
    } else if (hum > 60) {
      level = "high";
      score = 45;
      color = Colors.lightBlue;
      icon = Icons.water;
    } else if (hum >= 40 && hum <= 60) {
      level = "ideal";
      score = 100;
      color = Colors.green;
      icon = Icons.spa;
    } else if (hum >= 30) {
      level = "low";
      score = 65;
      color = Colors.orange;
      icon = Icons.dry;
    } else {
      level = "very_low";
      score = 30;
      color = Colors.deepOrange;
      icon = Icons.dry;
    }

    String title = level == "ideal"
        ? "💚 Humidité idéale"
        : (level == "high"
              ? "💧 Humidité élevée"
              : (level == "very_high"
                    ? "🌊 Humidité excessive"
                    : (level == "low"
                          ? "🍃 Air légèrement sec"
                          : "🏜️ Air très sec")));

    String message = messageTemplates["humidity"]![level]![Random().nextInt(2)];
    String action = level == "ideal"
        ? "🌟 Parfait"
        : (level == "high" || level == "very_high"
              ? "🌀 Activer déshumidificateur"
              : "💨 Activer humidificateur");

    return IARecommendation(
      title: title,
      message: message,
      action: action,
      icon: icon,
      color: color,
      score: score,
      priority: score <= 25
          ? "critical"
          : (score <= 50 ? "high" : (score <= 75 ? "medium" : "good")),
      value: "${hum.toStringAsFixed(1)}%",
    );
  }

  static IARecommendation analyzeAirQuality(int gazValue, bool gazDetecte) {
    String level;
    int score;
    Color color;
    IconData icon;

    if (gazDetecte) {
      level = "critical";
      score = 0;
      color = Colors.red.shade900;
      icon = Icons.warning;
    } else if (gazValue > 1200) {
      level = "very_high";
      score = 20;
      color = Colors.red;
      icon = Icons.warning;
    } else if (gazValue > 800) {
      level = "very_high";
      score = 30;
      color = Colors.deepOrange;
      icon = Icons.gas_meter;
    } else if (gazValue > 400) {
      level = "high";
      score = 50;
      color = Colors.orange;
      icon = Icons.air;
    } else if (gazValue > 200) {
      level = "medium";
      score = 75;
      color = Colors.yellow.shade800;
      icon = Icons.clean_hands;
    } else {
      level = "good";
      score = 100;
      color = Colors.green;
      icon = Icons.clean_hands;
    }

    String title = level == "critical"
        ? "🚨 ALERTE GAZ !"
        : (level == "very_high"
              ? "⚠️ Air très pollué"
              : (level == "high"
                    ? "😷 Air pollué"
                    : (level == "medium" ? "🌬️ Air modéré" : "🍃 Air pur")));

    String message = messageTemplates["gaz"]![level]![Random().nextInt(2)];
    String action = level == "critical"
        ? "🚪 Évacuer URGENCE"
        : (level == "very_high" || level == "high"
              ? "🪟 Aérer immédiatement"
              : "😌 Respirez tranquille");

    return IARecommendation(
      title: title,
      message: message,
      action: action,
      icon: icon,
      color: color,
      score: score,
      priority: score <= 25
          ? "critical"
          : (score <= 50 ? "high" : (score <= 75 ? "medium" : "good")),
      value: "Niveau: $gazValue",
    );
  }

  static IARecommendation analyzeObstacle(int distance, bool obstacleDetecte) {
    String level;
    int score;
    Color color;
    IconData icon;

    if (!obstacleDetecte) {
      level = "clear";
      score = 100;
      color = Colors.green;
      icon = Icons.check_circle;
    } else if (distance < 10) {
      level = "critical";
      score = 15;
      color = Colors.red;
      icon = Icons.warning_amber;
    } else if (distance < 20) {
      level = "high";
      score = 35;
      color = Colors.orange;
      icon = Icons.sensors;
    } else {
      level = "medium";
      score = 60;
      color = Colors.blue;
      icon = Icons.sensors;
    }

    String title = level == "clear"
        ? "✅ Voie libre"
        : (level == "critical"
              ? "🚨 Danger immédiat"
              : (level == "high"
                    ? "⚠️ Obstacle proche"
                    : "📢 Obstacle détecté"));

    String message = messageTemplates["obstacle"]![level]![Random().nextInt(2)];
    String action = level == "clear" ? "👍 Sécurisé" : "🔦 Vérifier la zone";

    return IARecommendation(
      title: title,
      message: message,
      action: action,
      icon: icon,
      color: color,
      score: score,
      priority: score <= 25
          ? "critical"
          : (score <= 50 ? "high" : (score <= 75 ? "medium" : "good")),
      value: obstacleDetecte ? "${distance}cm" : "Aucun",
    );
  }

  static double calculateGlobalScore(
    double temp,
    double hum,
    int gaz,
    bool gazDetecte,
    bool obstacleDetecte,
  ) {
    double score = 100.0;

    // Pénalités IA
    if (temp > 30 || temp < 18)
      score -= 25;
    else if (temp > 25)
      score -= 15;

    if (hum > 70 || hum < 30)
      score -= 25;
    else if (hum > 60)
      score -= 10;

    if (gazDetecte)
      score -= 60;
    else if (gaz > 800)
      score -= 30;
    else if (gaz > 400)
      score -= 15;

    if (obstacleDetecte) score -= 20;

    return max(score, 0);
  }

  static String getGlobalMessage(double score) {
    if (score >= 90) {
      return "🏆 EXCEPTIONNEL ! Score IA : ${score.toStringAsFixed(0)}%. Votre maison atteint l'excellence environnementale. Tous les paramètres sont optimaux !";
    } else if (score >= 75) {
      return "👍 TRÈS BON ! Score IA : ${score.toStringAsFixed(0)}%. Votre environnement est de grande qualité. Quelques ajustements mineurs peuvent encore améliorer votre confort.";
    } else if (score >= 60) {
      return "📊 BON. Score IA : ${score.toStringAsFixed(0)}%. Votre maison offre un cadre de vie correct. Suivez nos recommandations pour atteindre l'idéal.";
    } else if (score >= 40) {
      return "⚠️ ATTENTION. Score IA : ${score.toStringAsFixed(0)}%. Plusieurs paramètres nécessitent votre intervention. L'IA vous guide vers les améliorations prioritaires.";
    } else if (score >= 20) {
      return "🚨 ALERTE ! Score IA : ${score.toStringAsFixed(0)}%. Votre environnement présente des risques modérés. Agissez rapidement sur les points critiques.";
    } else {
      return "🆘 URGENCE SANITAIRE ! Score IA : ${score.toStringAsFixed(0)}%. DANGER IMMÉDIAT pour votre santé ! Suivez IMPÉRATIVEMENT toutes les recommandations d'urgence ci-dessous.";
    }
  }
}

// PAGE 2 : Dashboard Smart Home
class SmartHomePage extends StatefulWidget {
  const SmartHomePage({super.key});

  @override
  State<SmartHomePage> createState() => _SmartHomePageState();
}

class _SmartHomePageState extends State<SmartHomePage>
    with SingleTickerProviderStateMixin {
  // Données des capteurs
  double temperature = 0;
  double humidite = 0;
  int gazValue = 0;
  bool gazDetecte = false;
  bool obstacleDetecte = false;
  int distanceObstacle = 0;
  bool ledAllumee = false;

  String espIp = "10.175.183.226";
  bool isLoading = true;
  String errorMessage = "";

  // Recommandations IA
  List<IARecommendation> recommendations = [];
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    fetchSensorData();
    startPeriodicRefresh();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void startPeriodicRefresh() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        fetchSensorData();
        startPeriodicRefresh();
      }
    });
  }

  // Générer toutes les recommandations IA
  void generateRecommendations() {
    List<IARecommendation> newRecommendations = [];

    // Analyse par le moteur IA
    newRecommendations.add(SmartHomeAI.analyzeTemperature(temperature));
    newRecommendations.add(SmartHomeAI.analyzeHumidity(humidite));
    newRecommendations.add(SmartHomeAI.analyzeAirQuality(gazValue, gazDetecte));
    newRecommendations.add(
      SmartHomeAI.analyzeObstacle(distanceObstacle, obstacleDetecte),
    );

    // Trier par score (urgence)
    newRecommendations.sort((a, b) => a.score.compareTo(b.score));

    setState(() {
      recommendations = newRecommendations;
      _animationController.forward(from: 0);
    });
  }

  Future<void> fetchSensorData() async {
    try {
      final response = await http
          .get(Uri.parse('http://$espIp/api/data'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        setState(() {
          temperature = (data['temperature'] ?? 0).toDouble();
          humidite = (data['humidite'] ?? 0).toDouble();
          gazValue = data['gaz_valeur'] ?? 0;
          gazDetecte = data['gaz_alerte'] ?? false;
          obstacleDetecte = data['obstacle_detecte'] ?? false;
          distanceObstacle = data['distance_cm'] ?? 0;
          ledAllumee = data['led_etat'] ?? false;
          isLoading = false;
          errorMessage = "";
        });

        generateRecommendations();
      } else {
        setState(() {
          errorMessage = "Erreur serveur: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Connexion impossible à l'ESP32\nVérifiez l'IP: $espIp";
        isLoading = false;
      });
    }
  }

  Future<void> toggleLED() async {
    bool nouvelEtat = !ledAllumee;
    String etatStr = nouvelEtat ? "on" : "off";

    try {
      final response = await http
          .get(Uri.parse('http://$espIp/led/toggle?state=$etatStr'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        String reponse = response.body.trim();
        setState(() {
          ledAllumee = (reponse == "ON");
        });

        // ✅ CORRIGÉ : Vérifier si mounted avant d'utiliser context
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ledAllumee ? '💡 LED allumée' : '💡 LED éteinte'),
              backgroundColor: ledAllumee ? Colors.orange : Colors.grey,
              duration: const Duration(seconds: 1),
            ),
          );
        }
        await fetchSensorData();
      }
    } catch (e) {
      // ✅ CORRIGÉ : Vérifier si mounted avant d'utiliser context
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: ${e.toString().substring(0, 50)}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Dashboard Smart Home',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: fetchSensorData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: fetchSensorData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (errorMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          errorMessage,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (!isLoading) ...[
                _buildGradientCard(
                  title: "Environnement",
                  icon: Icons.thermostat,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSensorTile(
                          icon: Icons.thermostat,
                          label: "Température",
                          value: "${temperature.toStringAsFixed(1)}°C",
                          color: _getTempColor(),
                        ),
                      ),
                      Container(height: 60, width: 1, color: Colors.white30),
                      Expanded(
                        child: _buildSensorTile(
                          icon: Icons.water_drop,
                          label: "Humidité",
                          value: "${humidite.toStringAsFixed(1)}%",
                          color: _getHumidityColor(),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                _buildGazCard(),
                const SizedBox(height: 16),
                _buildObstacleCard(),
                const SizedBox(height: 16),
                _buildLEDCard(),
                const SizedBox(height: 24),

                // ========== RECOMMANDATIONS IA ==========
                if (recommendations.isNotEmpty) ...[
                  _buildAIRecommendationsHeader(),
                  const SizedBox(height: 12),

                  // Score global IA
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          SmartHomeAI.calculateGlobalScore(
                                    temperature,
                                    humidite,
                                    gazValue,
                                    gazDetecte,
                                    obstacleDetecte,
                                  ) >
                                  70
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          Colors.white,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color:
                            SmartHomeAI.calculateGlobalScore(
                                  temperature,
                                  humidite,
                                  gazValue,
                                  gazDetecte,
                                  obstacleDetecte,
                                ) >
                                70
                            ? Colors.green.withAlpha(38)
                            : Colors.red.withAlpha(38),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.analytics,
                              size: 32,
                              color:
                                  SmartHomeAI.calculateGlobalScore(
                                        temperature,
                                        humidite,
                                        gazValue,
                                        gazDetecte,
                                        obstacleDetecte,
                                      ) >
                                      70
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                SmartHomeAI.getGlobalMessage(
                                  SmartHomeAI.calculateGlobalScore(
                                    temperature,
                                    humidite,
                                    gazValue,
                                    gazDetecte,
                                    obstacleDetecte,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  FadeTransition(
                    opacity: _animationController,
                    child: Column(
                      children: recommendations
                          .map((rec) => _buildAICard(rec))
                          .toList(),
                    ),
                  ),
                ],
              ],

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
        label: const Text("Retour"),
        backgroundColor: const Color(0xFF1A237E),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // ========== HEADER IA ==========
  Widget _buildAIRecommendationsHeader() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withAlpha(77),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Analyse IA",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A237E),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.purple.withAlpha(26),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "IA Active",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 2,
            width: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  // ========== CARTE IA ==========
  Widget _buildAICard(IARecommendation rec) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, rec.color.withAlpha(8)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: rec.color.withAlpha(26),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: rec.color.withAlpha(38), width: 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          rec.color.withAlpha(51),
                          rec.color.withAlpha(13),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: rec.color.withAlpha(51),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Icon(rec.icon, color: rec.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rec.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: rec.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rec.message,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 55,
                    height: 55,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 50,
                          height: 50,
                          child: CircularProgressIndicator(
                            value: rec.score / 100,
                            strokeWidth: 3,
                            backgroundColor: rec.color.withAlpha(51),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              rec.color,
                            ),
                          ),
                        ),
                        Text(
                          "${rec.score}",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: rec.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: rec.color.withAlpha(26),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.analytics, size: 14, color: rec.color),
                        const SizedBox(width: 4),
                        Text(
                          rec.value,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: rec.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: rec.priority == "critical"
                          ? Colors.red
                          : rec.priority == "high"
                          ? Colors.orange
                          : rec.priority == "medium"
                          ? Colors.blue
                          : Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      rec.priority == "critical"
                          ? "URGENT"
                          : rec.priority == "high"
                          ? "ÉLEVÉ"
                          : rec.priority == "medium"
                          ? "MOYEN"
                          : "BON",
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 10,
                          color: Colors.purple,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "IA",
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: rec.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb_outline, color: rec.color, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      rec.action,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: rec.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTempColor() {
    if (temperature > 30) return Colors.red;
    if (temperature > 25) return Colors.orange;
    if (temperature < 18) return Colors.blue;
    return Colors.green;
  }

  Color _getHumidityColor() {
    if (humidite > 70) return Colors.blue;
    if (humidite < 30) return Colors.orange;
    if (humidite >= 40 && humidite <= 60) return Colors.green;
    return Colors.lightBlue;
  }

  Widget _buildObstacleCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: obstacleDetecte
            ? const LinearGradient(
                colors: [Color(0xFFFF6B6B), Color(0xFFEE5A24)],
              )
            : const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.sensors, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    const Text(
                      "Détection d'Obstacles",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        obstacleDetecte
                            ? Icons.warning_amber
                            : Icons.check_circle,
                        color: Colors.white,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        obstacleDetecte
                            ? "⚠️ OBSTACLE DÉTECTÉ"
                            : "✅ AUCUN OBSTACLE",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (obstacleDetecte)
                        Text(
                          "Distance: $distanceObstacle cm",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withAlpha(230),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGazCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: gazDetecte
            ? const LinearGradient(
                colors: [Color(0xFFF44336), Color(0xFFD32F2F)],
              )
            : const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF388E3C)],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.gas_meter, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    const Text(
                      "Qualité de l'air",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        gazDetecte ? "⚠️ GAZ DÉTECTÉ" : "✅ AIR NORMAL",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Niveau: $gazValue / 4095",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withAlpha(230),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: gazValue / 4095,
                  backgroundColor: Colors.white.withAlpha(77),
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  minHeight: 10,
                ),
                const SizedBox(height: 8),
                Text(
                  "Seuil d'alerte: 1500",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withAlpha(204),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLEDCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: ledAllumee
            ? const LinearGradient(
                colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
              )
            : const LinearGradient(
                colors: [Color(0xFF78909C), Color(0xFF546E7A)],
              ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    const Text(
                      "Contrôle LED",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(51),
                    shape: BoxShape.circle,
                    boxShadow: ledAllumee
                        ? [
                            BoxShadow(
                              color: Colors.amber.withAlpha(128),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    size: 60,
                    color: ledAllumee ? Colors.amber : Colors.white70,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  ledAllumee ? "LED ALLUMÉE" : "LED ÉTEINTE",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: toggleLED,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: ledAllumee
                          ? const Color(0xFFD32F2F)
                          : const Color(0xFF388E3C),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      ledAllumee ? "Éteindre la LED" : "Allumer la LED",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientCard({
    required String title,
    required IconData icon,
    required LinearGradient gradient,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSensorTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool largeValue = false,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: largeValue ? 20 : 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
