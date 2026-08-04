// define the table positioning constraints
final float FLOOR_Y = 470;          //table legs
final float TABLE_TOP = 340;
final float TABLE_LEFT = 150;
final float TABLE_RIGHT = 750;

// ball physics parameters
final float GRAVITY = 0.2;          // px/frame/frame
final float BOUNCE = 0.89;          // table bounce vertical speed
final float ROLL_FRICTION = 0.985;  // horizontal speed lost per bounce
final float MIN_ANGLE = 24;         // degrees above horizontal
final float MAX_ANGLE = 38;         // range of allowed angles - important for on-table trajectories
final float SERVE_SPEED = 8.8;      // px/frame
final float HIT_SPEED = 11;         // px/frame, higher than serve speed

// bat performance parameters
final float SWING_FRAMES = 18;
final float BACK_ANGLE = 0.45;
final float FORE_ANGLE = 0.40;
final float POWER_BONUS = 1.18;

// additional serve parameters - added to refine the serve
final float SERVE_MIN_ANGLE = -16;
final float SERVE_MAX_ANGLE = -5;


TennisTable table;
Ball ball;
int serveDir = 1;
Bat[] bats = new Bat[2];
Match match;

void setup() {
  size(900, 500);
  smooth();
  table = new TennisTable(TABLE_LEFT, TABLE_RIGHT, TABLE_TOP, FLOOR_Y);
  ball = new Ball(table);
  
  bats[0] = new Bat(115, +1, 190, 330, color(190, 40, 40));   // red rubber
  bats[1] = new Bat(785, -1, 190, 330, color(30, 30, 30));    // black rubber
  
  //ball.serve(serveDir);
  
  match = new Match(ball, bats);
}

void draw() {
  drawHall();              // simple background/environment
  table.display();

  bats[0].moveTo(mouseY);
  match.driveOpponent();   // opponent tracks the ball, but dodges anything going long

  for (int i = 0; i < bats.length; i++) bats[i].update();
  
  //ball.update();
  
  //for (int i = 0; i < bats.length; i++) bats[i].tryHit(ball);
  
  match.update();
  
  ball.display();
  
  for (int i = 0; i < bats.length; i++) bats[i].display();
  
  match.display();
  
  /*
  float lx = ball.predictLandingX();    // debugging trajectory - show where ball will land
  if (lx > 0) {
    stroke(255, 80, 80, 200);
    line(lx, TABLE_TOP - 14, lx, TABLE_TOP);
    noStroke();
    fill(255, 200, 200);
    textAlign(CENTER);
    text(nf(lx, 0, 0), lx, TABLE_TOP - 20);
  }
  */
  
  /*
  if (ball.offTable()) {
    serveDir = -serveDir;
    ball.serve(serveDir);
  }
  */
}

// background for table to "sit in"
void drawHall() {
  background(30, 38, 54);
  noStroke();
  fill(44, 54, 74);
  rect(0, FLOOR_Y, width, height - FLOOR_Y);          // floor
  stroke(66, 80, 106);
  line(0, FLOOR_Y, width, FLOOR_Y);
}

void mousePressed() { bats[0].startSwing(); }

void keyPressed() {
  if (key == ' ') {
    match.toss();
  }
}
