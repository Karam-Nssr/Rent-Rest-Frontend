import 'package:flutter/material.dart';

import '../../data/constants.dart';
<<<<<<< HEAD

=======
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
class ContainerWidget extends StatelessWidget {
  const ContainerWidget({
    super.key,
    required this.title,
    required this.description,
  });
  final String title;
  final String description;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 1.0),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: KTextStyle.titleTealText,
              ),
              Text(
                description,
                style: KTextStyle.descriptionText,
              )
            ],
          ),
        ),
      ),
    );
  }
}
