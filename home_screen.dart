import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'destination_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  final TextEditingController _controllerText = TextEditingController();
  bool _isLoading = false;

  // 🔑 Replace with your Gemini API key
  final String _apiKey = "AIzaSyDLtuluYMV1qc2nVeHMT1uct6bUyHnnRZI";
  @override
  void initState() {
    super.initState();

    // Gradient animation
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _color1 = ColorTween(
      begin: const Color(0xFFFF7E5F),
      end: const Color(0xFFfeb47b),
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));

    _color2 = ColorTween(
      begin: const Color(0xFF6A82FB),
      end: const Color(0xFFFC5C7D),
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bgController.dispose();
    _controllerText.dispose();
    super.dispose();
  }

  // ✅ Gemini API Call (v1beta + supported model)
  Future<void> _searchLocation() async {
    final location = _controllerText.text.trim();
    if (location.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$_apiKey",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text":
                      "You are a travel assistant. In 200 words, describe $location as a travel destination. Include 3 attractions, best time to visit, one local tip, and a short restaurant suggestion."
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        String aiResponse = "No response from AI.";
        if (data["candidates"] != null &&
            data["candidates"][0]["content"]["parts"] != null) {
          aiResponse =
              data["candidates"][0]["content"]["parts"][0]["text"] ?? aiResponse;
        }

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DestinationScreen(
              title: location,
              description: aiResponse,
            ),
          ),
        );
      } else {
        throw Exception("API error ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_color1.value!, _color2.value!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Title
                  const Text(
                    "WanderAI",
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                      shadows: [
                        Shadow(
                          blurRadius: 12,
                          color: Colors.black38,
                          offset: Offset(2, 2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search field
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(255, 255, 255, 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white30, width: 1),
                      ),
                      child: TextField(
                        controller: _controllerText,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Enter a destination',
                          hintStyle: TextStyle(
                            color: Color.fromRGBO(255, 255, 255, 0.7),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _searchLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.deepOrange,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.black)
                        : const Text(
                            "Search",
                            style: TextStyle(fontSize: 18),
                          ),
                  ),

                  const Spacer(),

                  // Footer
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      "Made with ❤️ WanderAI",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
