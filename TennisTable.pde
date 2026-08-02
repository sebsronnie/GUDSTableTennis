class TennisTable {
  float leftX, rightX;          // playing surface edges
  float topY;                   // playing surface height
  float floorY;                 // bottom of logs
  float thickness = 10;
  
  // legs data - array containing offset and width of each leg
  float[][] legSpec = {
    {35,20},                    // left leg, offset >= 0 means we measure from left edge of table
    {-35,20}                    // right leg, offset < 0 means we measure from right edge of table
  };
  float[] legX;                 // derived screen positions
  
  float netX;
  float netHeight = 48;
  float netW = 6;
  float clampDrop = 5;          // net stand bottom
  
  TennisTable(float leftX, float rightX, float topY, float floorY) {
    this.leftX = leftX;
    this.rightX = rightX;
    this.topY = topY;
    this.floorY = floorY;
    
    // resolve each leg's design offset into actual screen position
    legX = new float[legSpec.length];
    for (int i = 0; i < legSpec.length; i++) {
      float offset = legSpec[i][0];
      legX[i] = (offset >= 0) ? leftX + offset : rightX + offset;
    }
    
    netX = (leftX + rightX) * 0.5;
    
  }
  
  void display() {
    drawLegs();
    drawSurface();
    drawNet();
  }
  
  void drawLegs() {
    noStroke();
    for (int i = 0; i < legX.length; i++) {
      float w = legSpec[i][1];
      fill(62, 50, 42);
      rect(legX[i] - w * 0.5, topY + thickness, w, floorY - topY - thickness);
      fill(40, 32, 26);
      rect(legX[i] - w * 0.5 - 3, floorY - 6, w + 6, 6);          // bottom
    }
  }
  
  void drawSurface() {
    noStroke();
    fill(18, 86, 138);                              // blue top surface
    rect(leftX, topY, rightX - leftX, thickness);
    fill(240);
    rect(leftX, topY, rightX - leftX, 2);
  }
  
  void drawNet() {
    float netTop = topY - netHeight;
    
    noStroke();
    fill(228, 232, 240);
    rect(netX - netW * 0.5, netTop, netW, topY - netTop);
    
    fill(92, 98, 110);
    rect(netX - netW * 0.5 - 2, topY, netW + 4, thickness + clampDrop);
    
    fill(255);
    rect(netX - netW * 0.5 - 2, netTop, netW + 4, 5);
  }
  
  // attend to later
  boolean overTable(float x) { return x > leftX && x < rightX; }
  float surfaceY() { return topY; }
  float netTopY() { return topY - netHeight; }
  float netCentreX() { return netX; }
  float netHalfWidth() { return netW * 0.5; }
}
