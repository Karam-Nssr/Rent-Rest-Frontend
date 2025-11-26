import 'package:rent_rest/data/constants.dart';
import 'package:rent_rest/views/widgets/container_widget.dart';
import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:flutter/material.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 10.0,),
            HeroWidget(title: 'Welcome',),
            SizedBox(height: 5.0,),
            ...List.generate(5, (index) {
              return ContainerWidget(
                title:"Basic Layout",description:"The Description NIGGA",
              );
            },)
          ],
        ),
      ),
    );
  }
}