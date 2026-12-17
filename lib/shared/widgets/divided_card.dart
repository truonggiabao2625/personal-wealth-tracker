import 'package:flutter/material.dart';

/// Thẻ chứa nhiều dòng, giữa các dòng có vạch ngăn.
/// [indent] là khoảng chừa bên trái của vạch, để thẳng với chữ sau icon.
class DividedCard extends StatelessWidget {
  const DividedCard({super.key, required this.children, this.indent = 0});

  final List<Widget> children;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(indent: indent),
            children[i],
          ],
        ],
      ),
    );
  }
}
