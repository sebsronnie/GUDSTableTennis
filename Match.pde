final int READY = 0;                    // before starting the point by tossing and serving
final int TOSS = 1;                     // ball tossed in the air to be hit to start the point - serving
final int RALLY = 2;                    // rally is in progress
final int DEAD = 3;                     // rally ended after one of the player loses the point

class Match {
  int[] score = new int[2];              // one entry per player
  int server = 0;                        // 0 = me/human
  int servesLeft = 2;                    // each player serves twice in a row
  
  int state = READY;
  int deadTimer = 0;
  int readyTimer = 45;
  String message = "Your serve. Press SPACE to toss";
  
  Ball ball;
  Bat[] bats;
  
  Match(Ball ball, Bat[] bats) {
    this.ball = ball;
    this.bats = bats;
  }
  
  String name(int p) {
    return (p == 0) ? "Me" : "PC";
  }
  
  // serve
  void toss() {
    if (state != READY) {
      return;
    }
    
    ball.tossFor(bats[server]);
    state = TOSS;
    message = "";
  }
  
  // per frame processing (lol!)
  void update() {
    if (state == DEAD) {
      deadTimer--;
      if (deadTimer <= 0) newPoint();
      return;
    }
    
    if (state == READY) {
      if (server == 1) {
        readyTimer--;
        if (readyTimer <= 0) toss();
      }
      return;
    }
    
    ball.update();
    
    if (state == TOSS) {
      Bat s = bats[server];
      boolean descending = ball.vy > 0;                          // struck on the way down only
      boolean inZone = abs(ball.y - ball.serveStrikeY) <= 10;    // and only at the intended height

      if (descending && inZone && s.tryHit(ball)) {
        s.startSwing();                     // purely cosmetic follow-through
        ball.lastHitter = server;
        ball.serveInFlight = true;
        state = RALLY;
      }
    } else {
      for (int i = 0; i < bats.length; i++) {
        boolean legal = ball.mayStrike(i);
        //int bouncesBefore = ball.bouncesSinceHit;                // set it here, reset it with tryHit
        if (bats[i].tryHit(ball)) {
          ball.lastHitter = i;
          ball.serveInFlight = false;
          if (!legal) {
            endPoint(1 - i, name(i) + " hit it before it bounced");
            return;
          }
        }
      }
      // edge-triggered: only judge on the frame a bounce actually happened,
      // never on the accumulated state every frame
      if (ball.bouncedThisFrame) judgeBounces();
      if (state == DEAD) {
        return;
      }
    }
    
    if (ball.y - ball.r > FLOOR_Y || ball.offTable()) {
      judgeDeadBall();
    }    
  }
  
  // opponent control: track the ball, but step aside for anything that is going long.
  // a ball that will not land on my half is already the striker's error, so touching
  // it would be a volley and would hand the point straight back.
  void driveOpponent() {
    Bat ai = bats[1];
    float ready = (ai.minY + ai.maxY) * 0.5;

    if (state == TOSS && server == 1) {         // its own serve: sit at the strike height
      ai.moveTo(ball.serveStrikeY);
      return;
    }

    if (!ball.live || ball.vx <= 0) {           // nothing coming, return to the ready position
      ai.moveTo(ready);
      return;
    }

    boolean notYetBounced = (ball.bouncesOnSide[1] == 0);
    float landing = ball.predictLandingX();
    boolean goingLong = notYetBounced && (landing < 0 || landing > ball.table.rightX);

    if (goingLong) {
      float arriveY = ball.predictYAt(ai.x);    // where it will cross my plane
      ai.moveTo(abs(arriveY - ai.minY) > abs(arriveY - ai.maxY) ? ai.minY : ai.maxY);
    } else {
      ai.moveTo(ball.y);
    }
  }

  // umpiring
  void judgeBounces() {
    int hitter = ball.lastHitter;
    if (hitter < 0) {
      return;
    }
    int receiver = 1 - hitter;
    
    if (ball.bouncesOnSide[receiver] >= 2) {
      endPoint(hitter, name(receiver) + " failed to return");
      return;
    }
    
    if (ball.bouncesOnSide[hitter] >= 2) {
      endPoint(receiver, name(hitter) + " bounced it twice on their own half");
      return;
    }
    
    if (ball.serveInFlight) {
      // tt serve is supposed to bounce off server's side first
      if (ball.bouncesOnSide[receiver] == 1 && ball.bouncesOnSide[hitter] == 0) {
        endPoint(receiver, name(hitter) + " served straight onto the far half - tennis style!");
      } else if (ball.bouncesOnSide[receiver] == 1 && ball.bouncesOnSide[hitter] == 1) {
        ball.serveInFlight = false;        // valid serve, rally is on
        ball.bouncesOnSide[hitter] = 0;    // the serve's own-half bounce is spent, not a fault
      }
    } else {
      if (ball.bouncesOnSide[hitter] >= 1) {
        endPoint(receiver, name(hitter) + " landed it on their side");
      }
    }
  }
  
  void judgeDeadBall() {
    int hitter = ball.lastHitter;
    
    if (hitter < 0) {                  // toss was never struck
      endPoint(1 - server, name(server) + " missed their serve");
      return;
    }
    
    int receiver = 1 - hitter;
    
    if (ball.bouncesOnSide[receiver] >= 1) {
      endPoint(hitter, name(receiver) + " failed to return");
    } else {
      endPoint(receiver, name(hitter) + (ball.serveInFlight ? " failed to serve properly " : " sent it long"));
    }
  }
  
  void newPoint() {
    servesLeft--;
    if (servesLeft <= 0) {
      server = 1 - server;
      servesLeft = 2;
    }
    state = READY;
    readyTimer = 45;
    ball.live = false;
    message = (server == 0) ? "Your serve. Please press SPACE to toss" : "PC to serve";
  }
  
  void endPoint(int winner, String why) {
    if (state == DEAD) {
      return;
    }
    score[winner]++;
    message = why + ". Point goes to "+ name(winner);
    state = DEAD;
    deadTimer = 90;
    ball.live = false;
  }
  
  // gameplay details display
  void display() {
    textAlign(CENTER, TOP);
    
    fill(235);
    textSize(30);
    text(score[0] + " : " + score[1], width * 0.5, 14);
    
    textSize(12);
    fill(170, 182, 204);
    text((server == 0 ? "your serve": "PC serve") + " (" + servesLeft + " of 2)", width * 0.5, 52);
    
    if (message.length() > 0) {
      textSize(15);
      fill(255, 220, 150);
      text(message, width * 0.5, height - 42);
    }
    
    if (state == TOSS) {
      Bat s = bats[server];
      stroke(255, 220, 150, 110);
      strokeWeight(1);
      line(s.x - 34, ball.y, s.x + 34, ball.y);
      noStroke();
    }
  }
  
}
