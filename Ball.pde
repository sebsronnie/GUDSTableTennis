class Ball {
  float x, y;                      // current position
  float px, py;                    // previous position
  float vx, vy;
  float r = 8;
  
  int lastHitter = -1;             // 0 = me, 1 = computer, -1 if game is just starting
  int lastBounceSide = -1;         // 0 = left side, 1 = right half
  boolean serving = false;
  int bouncesSinceHit = 0;    
  boolean live = false;
  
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
    
    bouncesSinceHit = 0;
    live = true;
  }
  
  void update() {
    if (!live) {
      return;
    }
    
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
    
    // was ball above the surface last frame and below it now?
    boolean wasAbove = (py + r) <= surface;
    boolean nowBelow = (y + r) >= surface;
    
    if (wasAbove && nowBelow && table.overTable(x) && vy > 0) {
      y = surface - r;               // align exactly on surface
      vy = -vy * BOUNCE;
      vx *= ROLL_FRICTION;
      bouncesSinceHit++;
      lastBounceSide = (x < table.netCentreX()) ? 0 : 1;
      
      if (abs(vy) < 1.2) {
        vy = 0;                      // stop the bouncing, let it roll
      }
        
    }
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
    x = b.x + b.facing * 14;
    y = b.y - 20;
    px = x;
    py = y;
    vx = 0;
    vy = -4.5;
    
    bouncesSinceHit = 0;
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
  
}
