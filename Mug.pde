// ------ Mug that can spill coffee ------
class Mug {
  PVector position;
  PImage img;
  boolean isSpilled = false;
  CoffeeSplash splash;
  float w = 70;
  float h = 70;
  float angle = 0;
  float sf; // Scale factor for consistent sizing

  Mug(float x, float y, float scaleFactor) {
    this.position = new PVector(x, y);
    this.sf = scaleFactor;
    this.img = loadImage("mug.png");
    this.w *= sf;
    this.h *= sf;
  }

// ---- RENDERING -----
  void display() {
    pushMatrix();
    translate(position.x, position.y);
    rotate(angle);
    imageMode(CENTER);
    image(img, 0, 0, w, h);
    imageMode(CORNER);
    popMatrix();
  }

  // Renders the coffee splash if the mug is spilled
  void displaySplash() {
    if (isSpilled && splash != null) {
      splash.display();
    }
  }

  // ------ INTERACTION -----

  // Checks if the hand is over the mug
  boolean isMouseOver(float mx, float my) {
    float hitWidth = w * 0.5;
    float hitHeight = h * 0.5;
    return mx > position.x - hitWidth && mx < position.x + hitWidth &&
           my > position.y - hitHeight && my < position.y + hitHeight;
  }

  // If mug is pressed on
  void handleMousePressed(float mx, float my) {
    if (isMouseOver(mx, my)) {
      toggleSpill();
    }
  }

  // ------ SPILLING -----
  void toggleSpill() {
    if (!isSpilled) {
      isSpilled = true;
      angle = -HALF_PI; 
      splash = new CoffeeSplash(position.x - w/2, position.y + h/4, 400, sf);
    } else {
      isSpilled = false;
      angle = 0;
      splash = null;
    }
  }
}
