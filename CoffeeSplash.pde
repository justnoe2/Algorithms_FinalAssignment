// ----- Coffee Splash Effect -----
class CoffeeSplash {
  CoffeeDot[] dots;
  float centralX, centralY;
  color coffeeColor = #4B3621; 

  CoffeeSplash(float x, float y, int numDots, float sf) {
    this.centralX = x;
    this.centralY = y;
    dots = new CoffeeDot[numDots];
    
    // Gaussian distribution for dot positions and sizes
    float standardDeviation = 100 * sf;
    float radGaussian = (float) randomGaussian();
    
    for (int i = 0; i < dots.length; i++) {
      dots[i] = new CoffeeDot(coffeeColor);
      
      float dx = (float) randomGaussian();
      float posX = (dx * standardDeviation) + centralX;
      
      float dy = (float) randomGaussian();
      float posY = (dy * standardDeviation * 1.5) + centralY;
      
      float distance = dist(posX, posY, centralX, centralY) / (300.0 * sf); 
      float meanSize = (1.0 - distance) * 20 * sf; 
      float radius = abs((radGaussian * 10 * sf) + meanSize); 
      
      dots[i].setPosition(posX, posY, radius);
    }
  }

  // ---- RENDERING -----
  void display() {
    for (CoffeeDot dot : dots) {
      dot.display();
    }
  }
}

// ----- Single Drop Of Coffee -----
class CoffeeDot {
  float x, y, radius;
  color dotColor;

  CoffeeDot(color dotColor) {
    this.dotColor = dotColor;
  }

  void setPosition(float x, float y, float radius) {
    this.x = x;
    this.y = y;
    this.radius = radius;
  }

  // ----- RENDERING -----
  void display() {
    float tableTopY = height * 0.643; 
    float tableBottomY = height * 0.793; 
    
    // Check if the dot is within the table boundaries
    if (y >= tableTopY && y <= tableBottomY) {
      float progress = (y - tableTopY) / (tableBottomY - tableTopY); 
      
      float minX = lerp(width * 0.325, width * 0.215, progress);
      float maxX = lerp(width * 0.635, width * 0.695, progress);

      if (x >= minX && x <= maxX) {
        fill(dotColor);
        noStroke();
        ellipse(x, y, radius, radius * 0.4);
      }
    }
  }
}
