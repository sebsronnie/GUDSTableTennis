class Bat {
  float x;                       //fixed horizontal location
  float y;                       // for this version, only vertical movement allowed
  float minY, maxY;              // permitted vertical travel limits
  
  float bladeH = 58;             // blade (bat) length
  float bladeW = 10;             // blade thickness
  float handleL = 26;
  
  int facing;                    // 1 = hitting right, -1 = hitting left
  
  float angle = 0;               // swing angle
  float phase = 0;               // swing progress from 0 to 1
  boolean swinging = false;
  int hitCoolDown = 0;
  
  color rubberColour;
  
  Bat(float x, int facing, float minY, float maxY, color rubberColour) {
    this.x = x;
    this.facing = facing;
    this.minY = minY;
    this.maxY = maxY;
    this.rubberColour = rubberColour;
    this.y = (minY + maxY) * 0.5;
  }
  
  // define bat action geometry
  float pivotY() { return y + bladeH * 0.5; }
  float tipX() { return x + bladeH * sin(angle * facing); }
  float tipY() { return pivotY() - bladeH * cos(angle * facing); }
  
  // define gameplay action control
  void moveTo(float targetY) {
    y = constrain(targetY, minY, maxY);
  }
  
  void startSwing() {
    if (!swinging) { swinging = true; phase = 0; }
  }
  
  void update() {
    if (hitCoolDown > 0) {
      hitCoolDown--;
    }
    
    if (swinging) {
      phase += 1.0 / SWING_FRAMES;
      if (phase >= 1) { phase = 0; swinging = false; angle = 0; }
      else { angle = swingAngle(phase); }
    } else {
      angle *= 0.8;
    }
  }
  
  float swingAngle(float p) {
    if (p < 0.3) return lerp(0, -BACK_ANGLE, p/0.3);
    else if (p < 0.62) return lerp(-BACK_ANGLE, FORE_ANGLE, (p - 0.30)/0.32);
    else return lerp(FORE_ANGLE, 0, (p - 0.62)/0.38);                                       
  }
  
  boolean inPowerWindow() {
    return swinging && phase > 0/3 && phase < 0.62;
  }
  
  // render the paddle - tricky!
  void display() {
    pushMatrix();
      translate(x, pivotY());       // origin is now the wrist
      rotate(angle * facing);       // the whole bat turns about the wrist
      scale(facing, 1);             // mirror, so one drawing serves both bats

      noStroke();

      fill(150, 105, 58);                                   // handle
      rect(-4, 0, 8, handleL, 3);
      fill(120, 82, 44);
      rect(-4, handleL - 8, 8, 8, 3);                       // butt of the handle

      fill(216, 186, 142);                                  // wooden blade core
      rect(-bladeW * 0.5, -bladeH, bladeW, bladeH, 3);

      fill(rubberColour);                                      // rubber on the +x face
      rect(bladeW * 0.5 - 4, -bladeH, 4, bladeH, 2);

      if (inPowerWindow()) {                                // flash while live
        fill(255, 240, 160, 120);
        rect(bladeW * 0.5 - 6, -bladeH, 6, bladeH, 2);
      }
    popMatrix();
  }
  
  // collision - hitting the ball
  boolean tryHit(Ball b) {
    if (hitCoolDown > 0) {
      return false;
    }
    if (!b.serving && b.vx * facing >= 0) { 
      return false;   // ball is not travelling toward this bat
    }

    // closest point on the blade segment (wrist -> tip) to the ball centre
    float ax = x, ay = pivotY();
    float bx = tipX(), by = tipY();
    float dx = bx - ax, dy = by - ay;

    float t = ((b.x - ax) * dx + (b.y - ay) * dy) / (dx * dx + dy * dy);
    t = constrain(t, 0, 1);
    float cx = ax + t * dx;
    float cy = ay + t * dy;

    if (dist(b.x, b.y, cx, cy) > b.r + bladeW * 0.5) return false;

    // t is 0 at the wrist end of the blade, 1 at the tip:
    // catch it high and it lifts, catch it low and it drives flat
    //float deg = map(t, 0, 1, MIN_ANGLE, MAX_ANGLE) + random(-1.5, 1.5);
    //deg = constrain(deg, MIN_ANGLE, MAX_ANGLE);

    //float a     = radians(deg);
    //float speed = HIT_SPEED * (inPowerWindow() ? POWER_BONUS : 1.0);
    
    float loA = b.serving ? SERVE_MIN_ANGLE : MIN_ANGLE;
    float hiA = b.serving ? SERVE_MAX_ANGLE : MAX_ANGLE;
    float base = b.serving ? SERVE_SPEED : HIT_SPEED;
    
    float deg = map(t, 0, 1, loA, hiA) + random(-1.5, 1.5);
    deg = constrain(deg, loA, hiA);
    
    float a = radians(deg);
    float speed = base * ((!b.serving && inPowerWindow()) ? POWER_BONUS : 1.0);

    b.vx =  facing * speed * cos(a);
    b.vy = -speed * sin(a);
    b.x  = cx + facing * (b.r + bladeW);     // push clear so we cannot re-hit next frame
    b.clearBounces();

    hitCoolDown = 8;
    b.serving = false;
    return true;
  }
  
}
