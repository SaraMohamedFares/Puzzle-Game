import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'dart:math';

class SwapPuzzle extends StatefulWidget {
  const SwapPuzzle({super.key});

  @override
  State<SwapPuzzle> createState() => _SwapPuzzleState();
}

class _SwapPuzzleState extends State<SwapPuzzle> {

  final AudioPlayer player = AudioPlayer();

  Timer? timer;
  int seconds = 0;

  @override
  void initState() {
    super.initState();
    startTimer();
  }


  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
      setState(() {
        seconds++;
      });
    });
  }

  void playSound() async {
    await player.play(AssetSource('audios/tada-fanfare-a-6313.mp3'));
  }
  String state = "Play";
  int count=0;
  List<int> numbers = (List.generate(9, (index) => index)..shuffle(Random()));

   swapTiles(int dragged, int target)  {
     setState(() {
       // startTimer();
       final draggedIndex = numbers.indexOf(dragged);
       final targetIndex = numbers.indexOf(target);
         numbers[draggedIndex] = target;
         numbers[targetIndex] = dragged;
         count++;

       if (numbers.join() == List.generate(9, (i) => i).join()) {
           state = "🎉 Puzzle Solved";
           playSound();
           final snackBar = SnackBar(content: Text("🎉 Puzzle Solved with $count moves and $seconds seconds"));
           ScaffoldMessenger.of(context).showSnackBar(snackBar);
           timer?.cancel();
         }
       else {
         state='Play';
       }

     });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Swap Puzzle"),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                numbers.shuffle(Random());
                state = "Play";
                count=0;
                seconds=0;
                startTimer();
              });
            },
            icon: const Icon(Icons.shuffle),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(state, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 15),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3),
                itemCount: numbers.length,
                itemBuilder: (context, index) {
                  final number = numbers[index];

                  return DragTarget<int>(
                    onWillAcceptWithDetails: (details) => details.data != number,
                    onAcceptWithDetails: (details) {
                      swapTiles(details.data, number);
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Draggable<int>(
                        data: number,
                        feedback: SizedBox(
                          width: 100,
                          height: 100,
                          child: Card(
                            color: Colors.blue[900],
                            child: Center(
                              child: Text(
                                "$number",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                        childWhenDragging: const Card(
                          color: Colors.white,
                          elevation: 0,
                        ),
                        child: Card(
                          color: Colors.blue,
                          child: Center(
                            child: Text(
                              "$number",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 40,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(
                height: 300,
                child: Column(
                  children: [
                    Text("Number of moves: $count",style: TextStyle(fontSize: 25),),
                    SizedBox(height: 10,),
                    Text("Time: $seconds sec",style: TextStyle(fontSize: 25),)
                  ],
                )
            ),

          ],
        ),
      ),
    );
  }
}
