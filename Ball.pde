class Ball {
  float x, y;                      // current position
  float px, py;                    // previous position
  float vx, vy;
  float r = 8;
  
  int lastHitter = -1;             // 0 = me, 1 = computer, -1 if game is just starting
  int lastBounceSide = -1;         // 0 = left side, 1 = right half
  boolean serving = false;
  int[] bouncesOnSide = new int[2];   
  boolean serveInFlight = false;
  boolean live = false;

  float serveStrikeY;                 // fixed height a serve is meant to be struck at
  boolean bouncedThisFrame = false;   // true only on the frame a table bounce actually happens

  TennisTable table;
  
  Ball(TennisTable table) {
    this.table = table;
  }
  
  void serve(int direction) {
    x = (direction > 0) ? table.leftX + 40 : table.rightX - 40;
    y = table.surfaceY() - 40;
    px = x;
    py = y;
    
    float angle = radians(random(MIN_ANGLE, MAX_ANGLE));
    vx = direction * SERVE_SPEED * cos(angle);
    vy = -HIT_SPEED * sin(angle);
    
    //bouncesSinceHit = 0;
    live = true;
  }
  
  void update() {
    if (!live) {
      return;
    }

    bouncedThisFrame = false;   // cleared every frame, set again only by checkTable()

    px = x;
    py = y;
    
    vy += GRAVITY;
    x += vx;
    y += vy;
    
    checkNet();
    checkTable();
  }
  
  void checkTable() {
    float surface = table.surfaceY();

    boolean wasAbove = (py + r) <= surface;
    boolean nowBelow = (y  + r) >= surface;
    if (!(wasAbove && nowBelow && vy > 0)) return;

    // where along this frame's travel did the ball actually meet the surface?
    float span = (y + r) - (py + r);
    float f    = (span == 0) ? 0 : (surface - (py + r)) / span;
    float hitX = px + (x - px) * f;

    if (!table.overTable(hitX)) return;      // genuinely missed the table

    x  = hitX;
    y  = surface - r;
    vy = -vy * BOUNCE;
    vx *= ROLL_FRICTION;

    lastBounceSide = (hitX < table.netCentreX()) ? 0 : 1;
    bouncesOnSide[lastBounceSide]++;
    bouncedThisFrame = true;

    if (abs(vy) < 1.2) vy = 0;
  }
  
  void checkNet() {
    float nx = table.netCentreX();
    float half = table.netHalfWidth() + r;
    boolean crossed = (px < nx && x >= nx) || (px > nx && x <= nx);
    boolean overlap = abs(x - nx) < half;
    boolean belowNet = (y + r) > table.netTopY();
    
    if ((crossed || overlap) && belowNet) {
      x = (px < nx) ? nx - half : nx + half;
      vx *= -0.25;
      vy *= 0.4;
    }
  }
  
  // prepare to start the game by serving
  void tossFor(Bat b) {
    serveStrikeY = table.surfaceY() - 55;
    x = b.x + b.facing * 10;      // inside the blade's 13px capture radius, so no swing is needed
    y = serveStrikeY;
    px = x;
    py = y;
    vx = 0;
    vy = -3.7;
    
    clearBounces();
    serveInFlight = false;
    lastBounceSide = -1;
    lastHitter = -1;
    serving = true;
    live = true;
  }
  
  void display() {
    if (!live) {
      return;
    }
    
    drawShadow();
    noStroke();
    fill(255, 140, 30);              // orange ball
    ellipse(x, y, r * 2, r * 2);
    fill(255, 200, 140, 180);
    ellipse(x - r * 0.3, y - r * 0.3, r * 0.7, r * 0.7);
  }
  
  void drawShadow() {
    if (!table.overTable(x)) {
      return;
    }
    
    float surface = table.surfaceY();
    float height = constrain(surface - y, 0, 200);
    float fade = map(height, 0, 200, 90, 10);
    float wide = map(height, 0, 200, r * 2.0, r * 3.2);
    noStroke();
    fill(0, fade);
    ellipse(x, surface + 2, wide, 4);
  }
  
  boolean offTable() {
    return (y - r > height) || (x < -40) || (x > width + 40);
  }
  
  float predictLandingX() {
    float target = table.surfaceY() - r;
    float a = 0.5 * GRAVITY;
    float b = vy;
    float c = y - target;
    float disc = b * b - 4 * a * c;
    
    if (disc < 0) return -1;
    
    float t = (-b + sqrt(disc)) / (2 * a);

    return x + vx * t;
  }

  // where will the ball be vertically when it reaches this x? (ignores bounces)
  float predictYAt(float targetX) {
    if (abs(vx) < 0.001) return y;
    float t = (targetX - x) / vx;
    if (t < 0) return y;                       // already past that point
    return y + vy * t + 0.5 * GRAVITY * t * t;
  }
  
  void clearBounces() { bouncesOnSide[0] = 0; bouncesOnSide[1] = 0; }
  int totalBounces() { return bouncesOnSide[0] + bouncesOnSide[1]; }
  boolean mayStrike(int p) { return bouncesOnSide[p] > 0; }
}
