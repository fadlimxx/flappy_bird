import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/input.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;


class FlappyGame extends FlameGame with TapDetector {
  
  late ui.Image bgImage;

  double birdY = 300;
  double velocity = 0;

  final double gravity = 900;
  final double jumpForce = -300;

  //pipe
  double pipeX = 400;
  double pipeGap = 180;
  double pipeHeight = 200;

  int score = 0;
  bool gameover = false;

  @override
  void update(double dt) {
    super.update(dt);
    if (gameover) return;

    //bird physics
    velocity += gravity * dt;
    birdY += velocity * dt;

    //pipe movement
    pipeX -= 200 * dt;
    if (pipeX < -80) {
      pipeX = size.x;
      pipeHeight = Random().nextDouble() * 300 + 50;
      score++;
    }

    //collision detection
    if (birdY < 0 || birdY > size.y - 40) {
      gameover = true;
    }

    // if (pipeX < 120 && pipeX + 80 > 80) {
    //   if (birdY < pipeHeight || birdY + 40 > pipeHeight + pipeGap) {
    //     gameover = true;
    //   }
    // }
  
    double pacmanX = 40 + 20; // tengah pacman (x)
    double pacmanY = birdY + 20; // tengah pacman (y)
    double radius = 18;

    // cek tabrakan dengan pipa
    if (pipeX < pacmanX + radius && pipeX + 80 > pacmanX - radius) {
      if (pacmanY - radius < pipeHeight ||
          pacmanY + radius > pipeHeight + pipeGap) {
        gameover = true;
      }
    } 
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    bgImage = await images.load('backgournd.jpeg');
  }


  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    //background
 canvas.drawImageRect(
      bgImage,
      Rect.fromLTWH(0, 0, bgImage.width.toDouble(), bgImage.height.toDouble()),
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint(),
    );



    //bird
    // canvas.drawRect(
    //   Rect.fromLTWH(40, birdY, 40, 40),
    //   Paint()..color = Colors.yellow,
    // );
    // mata pacman


    final paint = Paint()..color = Colors.yellow;

    canvas.drawArc(
      Rect.fromLTWH(40, birdY, 40, 40),
      pi / 4, // sudut awal (mulut)
      3 * pi / 2, // besar bukaan (sisa lingkaran)
      true,
      paint,
    );

    canvas.drawCircle(
      Offset(40 + 25, birdY + 10),
      3,
      Paint()..color = Colors.black,
    );

    //pipe
    canvas.drawRect(
      Rect.fromLTWH(pipeX, 0, 80, pipeHeight),
      Paint()..color = const Color.fromARGB(255, 22, 188, 61),
    );

    //gap
    canvas.drawRect(
      Rect.fromLTWH(pipeX, pipeHeight + pipeGap, 80, size.y),
       Paint()..color = const Color.fromARGB(255, 22, 188, 61),
    );

    //score
    drawText(canvas, 'Score: $score', 10, 10);

    if (gameover) {
      drawText(canvas, 'Game Over', size.x / 2 - 80, size.y / 2);
      drawText(canvas, 'Tap to Restart', size.x / 2 - 100, size.y / 2 + 40);
    }
  }

  @override
  void onTapDown(TapDownInfo info) {
    super.onTapDown(info);
    if (gameover) {
      resetGame();
    } else {
      velocity = jumpForce;
    }
  }

  void resetGame() {
    gameover = false;
    birdY = 300;
    velocity = 0;
    pipeX = 400;
    pipeHeight = 200;
    score = 0;
  }

  //score
  void drawText(Canvas canvas, String text, double x, double y) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(x, y));
  }
}
