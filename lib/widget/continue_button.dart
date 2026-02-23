import 'package:flutter/material.dart';
import 'package:project_sign/screens/navigation_screen.dart';

class ContinueButton extends StatelessWidget {
  const ContinueButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MenuScreen()),
        );
      },
      child: Text("Go to Navigation"),
    );
  }
}
