import 'package:flutter/material.dart';

class ResponsivePage extends StatelessWidget {
  const ResponsivePage({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isLarge = mq.size.width >= 768;

    return Scaffold(
      appBar: AppBar(title: Text('Responsive Page')),
      body: Row(
        children: [
          if (isLarge)
            Container(
              color: Colors.green,
              width: 200,
              child: Center(child: Text('Large screen (${mq.size.width.toStringAsFixed(0)} px)')),
            ),
          Expanded(
            child: OrientationBuilder(
              builder: (context, orientation) {
                if (orientation == Orientation.portrait) {
                  return Column(
                    children: [
                      Expanded(
                        child: Container(
                          color: Colors.blue,
                          child: Center(child: Text('Portrait Mode - Top')),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: Colors.orange,
                          child: Center(child: Text('Portrait Mode - Bottom')),
                        ),
                      ),
                    ],
                  );
                } else {
                  return Row(
                    children: [
                      Expanded(
                        child: Container(
                          color: Colors.blue,
                          child: Center(child: Text('Landscape Mode - Left')),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          color: Colors.orange,
                          child: Center(child: Text('Landscape Mode - Right')),
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
