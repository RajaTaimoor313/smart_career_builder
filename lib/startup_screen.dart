import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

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

  // Track whether we're showing signup or login form
  bool _showLoginForm = false;

  // Animation controller for form flip animation
  late AnimationController _flipAnimationController;
  late Animation<double> _flipAnimation;

  final List<List<String>> cyclingTexts = [
    ["Create Professional Resume", "That Stand Out"],
    ["Showcase Your Skills &", "Land Your Dream Job"],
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
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _textController,
      curve: Curves.easeIn,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    _textController.forward();

    // 🔹 Cycling texts fade animation controller
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 500,
      ), // Reasonable duration for fade effect
    );

    _cyclingTextFadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // Start with fully visible text
    _fadeController.value = 1.0;

    // 🔹 Form flip animation controller
    _flipAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _flipAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Add listener to reset the controller when animation completes
    _flipAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Reset the controller after animation completes
        Future.delayed(Duration(milliseconds: 200), () {
          _flipAnimationController.reset();
        });
      }
    });

    // 🔹 Cycling texts controller (Desktop only)
    _pageController = PageController();

    // ✅ Safe start after first frame render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 3), _cycleTexts);
    });
  }

  // Animation controller for fade effect of cycling texts
  late AnimationController _fadeController;
  late Animation<double> _cyclingTextFadeAnimation;

  void _cycleTexts() {
    if (!mounted) return;

    if (_pageController.hasClients) {
      // First fade out the current text
      _fadeController.reverse().then((_) {
        // Change the page when fully faded out
        setState(() {
          _currentPage = (_currentPage + 1) % cyclingTexts.length;
          _pageController.jumpToPage(_currentPage);
        });

        // Then fade in the new text
        _fadeController.forward();
      });
    }

    Future.delayed(const Duration(seconds: 3), _cycleTexts);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _textController.dispose();
    _fadeController.dispose();
    _flipAnimationController.dispose();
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
                            fontSize: isDesktop ? 32 : 22,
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

                                // Cycling texts with fade animation
                                Expanded(
                                  child: FadeTransition(
                                    opacity: _cyclingTextFadeAnimation,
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
                                                  fontSize: 20,
                                                  color: Color(0xFFF8F8FF),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              cyclingTexts[index][1],
                                              style: GoogleFonts.mulish(
                                                textStyle: const TextStyle(
                                                  fontSize: 48,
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
                                ),
                              ],
                            ),
                          ),
                        ),

                        // RIGHT HALF (Form Box with animated border)
                        Expanded(
                          flex: 1,
                          child: AnimatedBuilder(
                            animation: _flipAnimationController,
                            builder: (context, child) {
                              // Calculate rotation angle
                              final rotationValue =
                                  _flipAnimation.value * math.pi;

                              // Determine if the card is in the second half of the animation

                              // Apply rotation and hide backside when flipping
                              return Transform(
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.001) // perspective
                                  ..rotateY(rotationValue),
                                alignment: Alignment.center,
                                // Hide content when card is perpendicular to viewer
                                child: Opacity(
                                  opacity: math.cos(rotationValue).abs() < 0.2
                                      ? 0.0
                                      : 1.0,
                                  child: child,
                                ),
                              );
                            },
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
                                        Color.lerp(
                                          Colors.black,
                                          Colors.grey,
                                          _bgController.value,
                                        )!,
                                        Color.lerp(
                                          Colors.grey,
                                          Colors.black,
                                          _bgController.value,
                                        )!,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // 🔹 Form Heading (Sign Up or Login)
                                        Text(
                                          _showLoginForm ? "Login" : "Sign Up",
                                          style: GoogleFonts.libreBaskerville(
                                            textStyle: const TextStyle(
                                              fontSize: 26,
                                              fontWeight: FontWeight.w500,
                                              color: Color(0xFF281E15),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 30),

                                        // Show Username field only for Sign Up form
                                        if (!_showLoginForm)
                                          TextField(
                                            decoration: InputDecoration(
                                              hintText: "Username",
                                              hintStyle: GoogleFonts.quicksand(
                                                textStyle: const TextStyle(
                                                  color: Color(0xFF281E15),
                                                ),
                                              ),
                                              border:
                                                  const OutlineInputBorder(),
                                            ),
                                          ),
                                        if (!_showLoginForm)
                                          const SizedBox(height: 20),

                                        // Email field for both forms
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

                                        // Password field for both forms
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

                                        // Submit button (Login or Sign Up)
                                        ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF281E15,
                                            ),
                                            foregroundColor: const Color(
                                              0xFFF0F8FF,
                                            ),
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
                                            _showLoginForm ? "Login" : "Submit",
                                            style: GoogleFonts.quicksand(),
                                          ),
                                        ),

                                        const SizedBox(height: 20),

                                        // Toggle between Login and Sign Up
                                        RichText(
                                          text: TextSpan(
                                            style: GoogleFonts.quicksand(
                                              textStyle: const TextStyle(
                                                color: Color(0xFF281E15),
                                                fontSize: 14,
                                              ),
                                            ),
                                            children: [
                                              TextSpan(
                                                text: _showLoginForm
                                                    ? "Forget Password? "
                                                    : "Already Registered? ",
                                              ),
                                              WidgetSpan(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    // Only trigger animation if not in login form (i.e., when text is "Login")
                                                    if (!_showLoginForm) {
                                                      // Run the flip animation
                                                      if (_flipAnimationController.status == AnimationStatus.dismissed) {
                                                        // Start the animation
                                                        _flipAnimationController.forward();
                                                        
                                                        // Change the form state halfway through the animation
                                                        Future.delayed(
                                                          Duration(milliseconds: 400),
                                                          () {
                                                            setState(() {
                                                              _showLoginForm = true; // Always set to true when coming from signup
                                                            });
                                                          },
                                                        );
                                                      }
                                                    }
                                                    // If already in login form (text is "Reset"), do nothing
                                                  },
                                                  child: Text(
                                                    _showLoginForm
                                                        ? "Reset"
                                                        : "Login",
                                                    style: GoogleFonts.quicksand(
                                                      textStyle:
                                                          const TextStyle(
                                                            color: Color(
                                                              0xFF281E15,
                                                            ),
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Only show "Don't have Account? Signup" when in login form
                                        if (_showLoginForm)
                                          const SizedBox(height: 10),
                                        if (_showLoginForm)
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
                                                  text: "Don't have Account? ",
                                                ),
                                                WidgetSpan(
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      // Run the flip animation
                                                      if (_flipAnimationController
                                                              .status ==
                                                          AnimationStatus
                                                              .dismissed) {
                                                        // Start the animation
                                                        _flipAnimationController
                                                            .forward();

                                                        // Change the form state halfway through the animation
                                                        Future.delayed(
                                                          Duration(
                                                            milliseconds: 400,
                                                          ),
                                                          () {
                                                            setState(() {
                                                              _showLoginForm =
                                                                  false;
                                                            });
                                                          },
                                                        );
                                                      }
                                                    },
                                                    child: Text(
                                                      "Signup",
                                                      style: GoogleFonts.quicksand(
                                                        textStyle:
                                                            const TextStyle(
                                                              color: Color(
                                                                0xFF281E15,
                                                              ),
                                                              decoration:
                                                                  TextDecoration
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
