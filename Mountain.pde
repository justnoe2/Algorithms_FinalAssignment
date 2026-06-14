// ----- Mountain in the background -----
class Mountain {
  float xoff, yoff, h;
  color col;
  float currentXoff;
  float sf; // Scale factor for consistent sizing
  
  // Internal constants for noise generation
  float noiseStep = 0.01;
  float timeStep = 0.005;
  float resolution = 10.0;

  Mountain(float yOffset, color colour, float high, float scaleFactor) {
    yoff = yOffset;
    col = colour;
    h = high;
    sf = scaleFactor;
  }

  void display(float xOffset) {
    // Increment the y-offset for time-based noise
    yoff += timeStep;
    
    xoff = xOffset;
    currentXoff = xOffset;
    
    fill(col);
    
    // Polygon
    beginShape();

    // Iterate over horizontal pixels
    for (float x = 0; x <= width; x += resolution) {
      // Calculate a y value according to noise
      float topLimit = height * 0.257; 
      float y = map(noise(xoff, yoff), 0, 1, h, topLimit);

      vertex(x, y);
      xoff += noiseStep;
    }
    
    vertex(width, height);
    vertex(0, height);
    endShape(CLOSE);
  }

 // ----- CALCULATIONS -----

  // Get the height of the mountain at a specific x-coordinate
  float getHeightAt(float x, float xOffset) {
    float clampedX = constrain(x, 0, width);
    float x_noise = calculateNoiseX(clampedX, xOffset);
    float topLimit = height * 0.257;
    return map(noise(x_noise, yoff), 0, 1, h, topLimit);
  }

  // Calculate the noise x-coordinate
  float calculateNoiseX(float x, float xOffset) {
    return xOffset + (x / resolution) * noiseStep;
  }
}