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
final float SERVE_SPEED = 9.5;      // px/frame
final float HIT_SPEED = 11;         // px/frame, higher than serve speed

TennisTable table;
Ball ball;
int serveDir = 1;

void setup() {
  size(900, 500);
  smooth();
  table = new TennisTable(TABLE_LEFT, TABLE_RIGHT, TABLE_TOP, FLOOR_Y);
  ball = new Ball(table);
  ball.serve(serveDir);
}

void draw() {
  drawHall();              // simple backgroudn/environment
  table.display();
  
  ball.update();
  ball.display();
  
  if (ball.offTable()) {
    serveDir = -serveDir;
    ball.serve(serveDir);
  }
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

void keyPressed() {
  if (key == ' ') {
    ball.serve(serveDir);
  }
}
