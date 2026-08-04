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
    return (p == 0) ? "Me" : "Computer";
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
      if (server == 1 && !s.swinging && ball.vy > 0) {          // PC hits the ball on the way down
        s.startSwing();
      }
      if (s.swinging && s.tryHit(ball)) {
        ball.lastHitter = server;
        state = RALLY;
      }      
    } else {
      for (int i = 0; i < bats.length; i++) {
        int bouncesBefore = ball.bouncesSinceHit;                // set it here, reset it with tryHit
        if (bats[i].tryHit(ball)) {
          ball.lastHitter = i;
          if (bouncesBefore == 0) {
            endPoint(1 - i, name(i) + " hit it before it bounced");
            return;
          }
        }
      }
      judgeBounces();
      if (state == DEAD) {
        return;
      }
    }
    
    if (ball.y - ball.r > FLOOR_Y || ball.offTable()) {
      judgeDeadBall();
    }    
  }
  
  // umpiring
  void judgeBounces() {
    
  }
  
  void judgeDeadBall() {
    
  }
  
  void newPoint() {
    
  }
  
  void endPoint(int winner, String why) {
    
  }
  
  // gameplay details display
  void display() {
    
  }
  
}
