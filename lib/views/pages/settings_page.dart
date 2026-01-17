import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: Duration(seconds: 5),
                    content: Text('Nigga!'),
                    behavior: SnackBarBehavior.floating,
                  )
                );
              }, child: Text('Click Me!')
              ),
              ElevatedButton(onPressed: () {
                showDialog(context: context, builder: (context) {
                  return AlertDialog(
                    title: Text('NIGGA!'),
                    content: Text('Alert!!!!'),
                    actions: [
                      FilledButton(onPressed: () {
                        Navigator.pop(context);
                      }, child: Text('Close'))
                    ],
                  );
                },
                );
              }, child: Text('Alert!')
              )
            ],
          ),
        ),
      ),
    );
  }
}

