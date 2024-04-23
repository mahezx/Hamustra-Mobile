import 'package:flutter/material.dart';
import 'package:hamustra_mobile/data/data.dart';
import 'package:hamustra_mobile/layout/custom_appbar.dart';
import 'package:flutter/services.dart';
import 'package:hamustra_mobile/screens/collection_screen.dart';
import 'package:hamustra_mobile/screens/explore_screen.dart';
import 'package:hamustra_mobile/screens/peminjaman_screen.dart';
import 'package:hamustra_mobile/screens/home_screen.dart';
import 'package:hamustra_mobile/screens/profile_screen.dart';



class MainLayout extends StatefulWidget {
  @override
  _MainLayoutState createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExploreScreen(),
    const CollectionScreen(),
    const PeminjamanScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
       appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: const CustomAppbar(),
      ),
        body: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
        ),
        bottomNavigationBar: PreferredSize(
          preferredSize: const Size.fromHeight(kBottomNavigationBarHeight + 5),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                currentIndex: _currentIndex,
                items: List.generate(
                  _screens.length,
                  (index) {
                    return BottomNavigationBarItem(
                      icon: Icon(
                        listOfIcons[
                            index], 
                        color:
                            _currentIndex == index ? kBiru : Colors.grey,
                      ),
                      label: '', 
                    );
                  },
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(
                    milliseconds: 300), 
                left: _currentIndex *
                        (MediaQuery.of(context).size.width / _screens.length) +
                    16.0,
                top: 0,
                child: Container(
                  width: MediaQuery.of(context).size.width / _screens.length -
                      32.0,
                  height: 2, 
                  color: kBiru,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(MainLayout());
}
