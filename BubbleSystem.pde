/**
 * BubbleSystem manages a collection of soap bubbles spawned from the blower.
 * Part of the Interactive Train Scene.
 */
class BubbleSystem {
  Bubble [] bubbles;
  PVector position = new PVector();
  PImage bubbleImg;
  float sf; // Scale factor for consistent sizing
  
  BubbleSystem(PVector position, int bubbleCount, float scaleFactor) {
    this.position.set(position);
    this.sf = scaleFactor;
    bubbleImg = loadImage("bubble.png");
    bubbles = new Bubble [bubbleCount];

    // Initialize bubbles with random velocities and positions
    for (int i = 0; i < bubbles.length; i++) {
      PVector velocity = PVector.random2D().mult(random(0.5, 3));
      velocity.x -= 2.0; 
      bubbles[i] = new Bubble(position.copy().add(25 * sf, -92 * sf), velocity, (int)(random(10, 50) * sf), bubbleImg);
      bubbles[i].lifetime = -1; 
    }
  }
  
// ----- UPDATE & RENDER -----

  void update(PVector blowerPos, float dt) {
    position.set(blowerPos);
    
    // Check if blower is near the girl's face
    float faceX = width * 0.77;
    float faceY = height * 0.543;
    boolean nearMouth = dist(position.x, position.y, faceX, faceY) < 100 * sf;
    
    // Update and remove dead bubbles
    for (int i = 0; i < bubbles.length; i++) {
      bubbles[i].update(dt);
      
      if (bubbles[i].isDead() && nearMouth) {
        PVector velocity = PVector.random2D().mult(random(0.5, 3));
        velocity.x -= 2.0; 
        bubbles[i] = new Bubble(position.copy().add(25 * sf, -92 * sf), velocity, (int)(random(10, 50) * sf), bubbleImg);
      }
    }
  }
  
  void render(){
    for (Bubble b : bubbles) {
      if (!b.isDead()) b.render();
    }
  }
}
