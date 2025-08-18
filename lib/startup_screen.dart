import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _textController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // For cycling text on desktop
  late PageController _pageController;
  int _currentPage = 0;
  final List<List<String>> cyclingTexts = [
    ["Create Professional Resumes That", "Stand Out"],
    ["Showcase Your Skills & Land Your", "Dream Job"],
    ["Get Smart Career Guidance", "Powered by AI"],
  ];

  final List<Color> colors1 = const [
    Color(0xFF0F2027),
    Color(0xFF203A43),
    Color(0xFF2C5364),
  ];
  final List<Color> colors2 = const [
    Color(0xFF2C5364),
    Color(0xFF203A43),
    Color(0xFF0F2027),
  ];

  @override
  void initState() {
    super.initState();

    // 🔹 Background animation controller
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // 🔹 Text animation controller
    _textController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));

    _fadeAnimation =
        CurvedAnimation(parent: _textController, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    _textController.forward();

    // 🔹 Cycling texts controller (Desktop only)
    _pageController = PageController();

    // ✅ Safe start after first frame render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 3), _cycleTexts);
    });
  }

  void _cycleTexts() {
    if (!mounted) return;

    if (_pageController.hasClients) {
      setState(() {
        _currentPage = (_currentPage + 1) % cyclingTexts.length;
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      });
    }

    Future.delayed(const Duration(seconds: 3), _cycleTexts);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _textController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: List.generate(colors1.length, (index) {
                  return Color.lerp(
                    colors1[index],
                    colors2[index],
                    _bgController.value,
                  )!;
                }),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 30),

                // 🔹 Heading Animation
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Center(
                      child: Text(
                        "Smart Career Builder",
                        style: GoogleFonts.philosopher(
                          textStyle: TextStyle(
                            fontSize: isDesktop ? 28 : 22,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF8F8FF),
                            letterSpacing: 1.5,
                          ),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // 🔹 Desktop → Left + Right halves
                if (isDesktop)
                  Expanded(
                    child: Row(
                      children: [
                        // LEFT HALF
                        Expanded(
                          flex: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Row with 3 options
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Text(
                                      "Create Resume",
                                      style: GoogleFonts.mulish(
                                        textStyle: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFF8F8FF),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "Show Skills",
                                      style: GoogleFonts.mulish(
                                        textStyle: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFF8F8FF),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "AI Mentor",
                                      style: GoogleFonts.mulish(
                                        textStyle: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFFF8F8FF),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 50),

                                // Cycling texts
                                Expanded(
                                  child: PageView.builder(
                                    controller: _pageController,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: cyclingTexts.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            cyclingTexts[index][0],
                                            style: GoogleFonts.mulish(
                                              textStyle: const TextStyle(
                                                fontSize: 16,
                                                color: Color(0xFFF8F8FF),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            cyclingTexts[index][1],
                                            style: GoogleFonts.mulish(
                                              textStyle: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFF8F8FF),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // RIGHT HALF (Form Box with animated border)
                        Expanded(
                          flex: 1,
                          child: AnimatedBuilder(
                            animation: _bgController,
                            builder: (context, _) {
                              return Container(
                                margin: const EdgeInsets.all(40),
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color.lerp(Colors.black, Colors.grey,
                                          _bgController.value)!,
                                      Color.lerp(Colors.grey, Colors.black,
                                          _bgController.value)!,
                                    ],
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F8FF),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  padding: const EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // 🔹 Sign Up Heading
                                      Text(
                                        "Sign Up",
                                        style: GoogleFonts.libreBaskerville(
                                          textStyle: const TextStyle(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w500,
                                            color: Color(0xFF281E15),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 30),

                                      // Username
                                      TextField(
                                        decoration: InputDecoration(
                                          hintText: "Username",
                                          hintStyle: GoogleFonts.quicksand(
                                            textStyle: const TextStyle(
                                              color: Color(0xFF281E15),
                                            ),
                                          ),
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Email
                                      TextField(
                                        decoration: InputDecoration(
                                          hintText: "Email",
                                          hintStyle: GoogleFonts.quicksand(
                                            textStyle: const TextStyle(
                                              color: Color(0xFF281E15),
                                            ),
                                          ),
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Password
                                      TextField(
                                        obscureText: true,
                                        decoration: InputDecoration(
                                          hintText: "Password",
                                          hintStyle: GoogleFonts.quicksand(
                                            textStyle: const TextStyle(
                                              color: Color(0xFF281E15),
                                            ),
                                          ),
                                          border: const OutlineInputBorder(),
                                        ),
                                      ),
                                      const SizedBox(height: 30),

                                      // Submit button
                                      ElevatedButton(
                                        onPressed: () {},
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF281E15),
                                          foregroundColor:
                                              const Color(0xFFF0F8FF),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 40,
                                            vertical: 15,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                        child: Text(
                                          "Submit",
                                          style: GoogleFonts.quicksand(),
                                        ),
                                      ),

                                      const SizedBox(height: 20),

                                      // Already Registered? Login
                                      RichText(
                                        text: TextSpan(
                                          style: GoogleFonts.quicksand(
                                            textStyle: const TextStyle(
                                              color: Color(0xFF281E15),
                                              fontSize: 14,
                                            ),
                                          ),
                                          children: [
                                            const TextSpan(
                                              text: "Already Registered? ",
                                            ),
                                            WidgetSpan(
                                              child: GestureDetector(
                                                onTap: () {},
                                                child: Text(
                                                  "Login",
                                                  style: GoogleFonts.quicksand(
                                                    textStyle: const TextStyle(
                                                      color: Color(0xFF281E15),
                                                      decoration: TextDecoration
                                                          .underline,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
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
          );
        },
      ),
    );
  }
}
