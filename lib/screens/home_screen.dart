
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/request_screen.dart';
import 'my_requests_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ogandams'),
        actions: [
          IconButton(
            onPressed: () async {
              await AuthService().signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
        ///center the button on teh screen
        body: Center(
          ///arrranges the button verticallly
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              ///navigates to teh screen where users usbmitt requests
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RequestScreen(),
                ),
              );
            },
            child: const Text('Request Support'),

          ),
          ///adds space between buttons
          const SizedBox(height: 16),

          /// navigates to the screen displaying user submiited requestes
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyRequestsScreen(),
                ),
              );
            },
            child: const Text('My Requests'),
          ),
],
        ),
          ),
    );
  }
}
