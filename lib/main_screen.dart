import 'package:flutter/material.dart';

import 'webview_container.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // ============================================
  // CHANGE THESE URLs TO YOUR DESIRED WEBPAGES
  // ============================================
  final List<String> _urls = [
    'https://www.cardekho.com/',
    'https://www.cars-data.com/', //  Change this URL
    'https://www.carwale.com/', // Change this URL
    'https://blog.hubspot.com/website/make-website-with-user-accounts', // Change this URL
  ];

  // GlobalKeys to access WebViewContainer states
  final GlobalKey<State<WebViewContainer>> _carsKey = GlobalKey();
  final GlobalKey<State<WebViewContainer>> _newsKey = GlobalKey();
  final GlobalKey<State<WebViewContainer>> _galleryKey = GlobalKey();
  final GlobalKey<State<WebViewContainer>> _settingsKey = GlobalKey();

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      WebViewContainer(key: _carsKey, initialUrl: _urls[0], title: 'CarDekho'),
      WebViewContainer(key: _newsKey, initialUrl: _urls[1], title: 'cars data'),
      WebViewContainer(
          key: _galleryKey, initialUrl: _urls[2], title: 'carwale'),
      WebViewContainer(
          key: _settingsKey, initialUrl: _urls[3], title: 'HubSpot'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Let each page handle back if it is a WebView
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        // If current page is a WebViewContainer, ask it to handle back
        GlobalKey<State<WebViewContainer>>? currentKey;
        if (_currentIndex == 0) {
          currentKey = _carsKey;
        } else if (_currentIndex == 1) {
          currentKey = _newsKey;
        } else if (_currentIndex == 2) {
          currentKey = _galleryKey;
        } else if (_currentIndex == 3) {
          currentKey = _settingsKey;
        }

        final result = WebViewContainer.maybePopFromKey(currentKey);
        if (result != null && await result) {
          // Allow pop if WebView says so
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        } else if (result == null) {
          // No WebView, allow pop
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        }
        // If WebView handled back navigation, don't pop
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.directions_car), label: 'CarDekho'),
            BottomNavigationBarItem(
                icon: Icon(Icons.search), label: 'cars data'),
            BottomNavigationBarItem(icon: Icon(Icons.web), label: 'carwale'),
            BottomNavigationBarItem(
                icon: Icon(Icons.menu_book), label: 'HubSpot'),
          ],
        ),
      ),
    );
  }
}
