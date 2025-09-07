import 'package:flutter/material.dart';
import 'package:recharge/pages/home_page.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  OnboardingPageState createState() => OnboardingPageState();
}

class OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  bool isLastPage = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Define gradients for each page
  final List<Gradient> _pageGradients = [
    const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF43CBFF),
        Color(0xFF6DECA2),
      ],
    ),
    const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Color(0xFF6DECA2),
        Color(0xFF43CBFF),
      ],
    ),
    const LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Color(0xFF43CBFF),
        Color(0xFF6DECA2),
      ],
    ),
  ];

  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();

    // Setup animation controller for transitions
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            // Background with current page gradient
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              decoration: BoxDecoration(
                gradient: _pageGradients[_currentPageIndex],
              ),
            ),

            Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (index) {
                      setState(() {
                        isLastPage = index == 2;
                        _currentPageIndex = index;
                      });
                      // Reset and restart animation on page change
                      _animationController.reset();
                      _animationController.forward();
                    },
                    children: [
                      buildPage(
                        title: "Scan Easily",
                        description: "Scan your recharge cards in a snap with our advanced AI technology!",
                        image: Icons.qr_code_scanner,
                        index: 0,
                      ),
                      buildPage(
                        title: "Paste Instantly",
                        description: "Paste numbers directly from clipboard with a single tap.",
                        image: Icons.paste,
                        index: 1,
                      ),
                      buildPage(
                        title: "Fast & Clean",
                        description: "No ads, smooth and minimal interface for the best user experience.",
                        image: Icons.flash_on,
                        index: 2,
                      ),
                    ],
                  ),
                ),

                // Bottom navigation container with adaptive gradient
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _getBottomContainerColor(),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () => _controller.jumpToPage(2),
                        child: Text(
                          "SKIP",
                          style: TextStyle(
                            color: _getTextColor(),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Center(
                        child: SmoothPageIndicator(
                          controller: _controller,
                          count: 3,
                          effect: ExpandingDotsEffect(
                            dotWidth: 10,
                            dotHeight: 10,
                            activeDotColor: _getActiveDotColor(),
                            dotColor: _getInactiveDotColor(),
                            spacing: 8,
                            expansionFactor: 3,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          if (isLastPage) {
                            // Navigate to main app
                            Navigator.pushReplacement(
                              context,
                              PageRouteBuilder(
                                pageBuilder: (context, animation, secondaryAnimation) => HomePage(),
                                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                transitionDuration: const Duration(milliseconds: 600),
                              ),
                            );
                          } else {
                            _controller.nextPage(
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeInOut,
                            );
                          }
                        },
                        child: Text(
                          isLastPage ? "GET STARTED" : "NEXT",
                          style: TextStyle(
                            color: _getTextColor(),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getBottomContainerColor() {
    // Create a slightly darker version of the primary gradient color
    final primaryColor = _pageGradients[_currentPageIndex].colors[0];

    // Adjust brightness based on page index for variety
    double factor = 0.85 + (_currentPageIndex * 0.05);

    return Color.alphaBlend(
      Colors.white.withOpacity(0.15),
      Color.lerp(primaryColor, Colors.black, 0.2)!.withOpacity(0.7),
    );
  }

  Color _getTextColor() {
    // Return white or slightly off-white text for better contrast
    return Colors.white.withOpacity(0.9);
  }

  Color _getActiveDotColor() {
    // Use a contrasting color for the active dot
    return Colors.white;
  }

  Color _getInactiveDotColor() {
    // Use a semi-transparent version of the active color
    return Colors.white.withOpacity(0.5);
  }

  Widget buildPage({
    required String title,
    required String description,
    required IconData image,
    required int index,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: _pageGradients[index],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated icon with subtle floating effect
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    image,
                    size: 100,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Title with slide animation
            SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Description with fade animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
//
// class OnboardingPage extends StatefulWidget {
//   const OnboardingPage({super.key});
//
//   @override
//   OnboardingPageState createState() => OnboardingPageState();
// }
//
// class OnboardingPageState extends State<OnboardingPage>
//     with SingleTickerProviderStateMixin {
//   final PageController _controller = PageController();
//   bool isLastPage = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Setup animation controller for transitions
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
//
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeInOut,
//       ),
//     );
//
//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOut,
//     ));
//
//     _animationController.forward();
//   }
//
//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         top: false,
//         child: Stack(
//           children: [
//             // Background with your gradient colors
//             Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color(0xFF43CBFF),
//                     Color(0xFF6DECA2),
//                   ],
//                 ),
//               ),
//             ),
//
//             Column(
//               children: [
//                 Expanded(
//                   child: PageView(
//                     controller: _controller,
//                     onPageChanged: (index) {
//                       setState(() => isLastPage = index == 2);
//                       // Reset and restart animation on page change
//                       _animationController.reset();
//                       _animationController.forward();
//                     },
//                     children: [
//                       buildPage(
//                         title: "Scan Easily",
//                         description: "Scan your recharge cards in a snap with our advanced AI technology!",
//                         image: Icons.qr_code_scanner,
//                         index: 0,
//                       ),
//                       buildPage(
//                         title: "Paste Instantly",
//                         description: "Paste numbers directly from clipboard with a single tap.",
//                         image: Icons.paste,
//                         index: 1,
//                       ),
//                       buildPage(
//                         title: "Fast & Clean",
//                         description: "No ads, smooth and minimal interface for the best user experience.",
//                         image: Icons.flash_on,
//                         index: 2,
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.15),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       TextButton(
//                         onPressed: () => _controller.jumpToPage(2),
//                         child: const Text(
//                           "SKIP",
//                           style: TextStyle(
//                             color: Colors.white70,
//                             fontWeight: FontWeight.w600,
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                       ),
//                       Center(
//                         child: SmoothPageIndicator(
//                           controller: _controller,
//                           count: 3,
//                           effect: ExpandingDotsEffect(
//                             dotWidth: 10,
//                             dotHeight: 10,
//                             activeDotColor: Colors.white,
//                             dotColor: Colors.white.withOpacity(0.5),
//                             spacing: 8,
//                             expansionFactor: 3,
//                           ),
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: () {
//                           if (isLastPage) {
//                             // Navigate to main app
//                             Navigator.pushReplacement(
//                               context,
//                               PageRouteBuilder(
//                                 pageBuilder: (context, animation, secondaryAnimation) =>HomePage(), // Replace with your main page
//                                 transitionsBuilder: (context, animation, secondaryAnimation, child) {
//                                   return FadeTransition(
//                                     opacity: animation,
//                                     child: child,
//                                   );
//                                 },
//                                 transitionDuration: const Duration(milliseconds: 600),
//                               ),
//                             );
//                           } else {
//                             _controller.nextPage(
//                               duration: const Duration(milliseconds: 600),
//                               curve: Curves.easeInOut,
//                             );
//                           }
//                         },
//                         child: Text(
//                           isLastPage ? "GET STARTED" : "NEXT",
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildPage({
//     required String title,
//     required String description,
//     required IconData image,
//     required int index,
//   }) {
//     // Create different gradients for each page using your color palette
//     final List<Gradient> gradients = [
//       const LinearGradient(
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//         colors: [
//           Color(0xFF43CBFF),
//           Color(0xFF6DECA2),
//         ],
//       ),
//       const LinearGradient(
//         begin: Alignment.topRight,
//         end: Alignment.bottomLeft,
//         colors: [
//           Color(0xFF6DECA2),
//           Color(0xFF43CBFF),
//         ],
//       ),
//       const LinearGradient(
//         begin: Alignment.bottomCenter,
//         end: Alignment.topCenter,
//         colors: [
//           Color(0xFF43CBFF),
//           Color(0xFF6DECA2),
//         ],
//       ),
//     ];
//
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         gradient: gradients[index],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Animated icon with subtle floating effect
//             SlideTransition(
//               position: _slideAnimation,
//               child: FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: Container(
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.15),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     image,
//                     size: 100,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 40),
//             // Title with slide animation
//             SlideTransition(
//               position: _slideAnimation,
//               child: FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: Text(
//                   title,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 32,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             // Description with fade animation
//             FadeTransition(
//               opacity: _fadeAnimation,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 40),
//                 child: Text(
//                   description,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     color: Colors.white70,
//                     height: 1.5,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }