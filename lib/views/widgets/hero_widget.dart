import 'package:flutter/material.dart';
<<<<<<< HEAD

=======
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
class HeroWidget extends StatelessWidget {
  const HeroWidget({super.key,required this.title});

  final String title;
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Hero(
          tag: 'hero1',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.0) ,
            child: Image.asset(
<<<<<<< HEAD
                'assets/images/login_background.jpg',
                color: Colors.teal,
                colorBlendMode: BlendMode.darken ,
            ),

=======
                'assets/images/modern-apartment.jpg',
                color: Colors.teal,
                colorBlendMode: BlendMode.darken ,
            ),
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
          ),
        ),
        FittedBox(
          child: Text(title,style: TextStyle(
            fontSize: 50.0,
            fontWeight: FontWeight.bold,
            letterSpacing: 50.0,
            color: Colors.white60,
          ),),
        )
      ],
    );
  }
}
