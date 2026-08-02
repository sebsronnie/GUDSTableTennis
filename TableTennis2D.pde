// define the table positioning constraints
final float FLOOR_Y = 470;          //table legs
final float TABLE_TOP = 340;
final float TABLE_LEFT = 150;
final float TABLE_RIGHT = 750;

TennisTable table;

void setup() {
  size(900, 500);
  smooth();
  table = new TennisTable(TABLE_LEFT, TABLE_RIGHT, TABLE_TOP, FLOOR_Y);
}

void draw() {
  drawHall();              // simple backgroudn/environment
  table.display();
}

// background for table to "sit in"
void drawHall() {
  background(16, 22, 34);
  noStroke();
  fill(28, 36, 52);
  rect(0, FLOOR_Y, width, height - FLOOR_Y);          // floor
  stroke(50, 62, 84);
  line(0, FLOOR_Y, width, FLOOR_Y);
}
