// ------ Bubble blower -------
class Blower {
  PVector position = new PVector();
  PVector initPosition = new PVector();
  PImage blower;
  boolean dragging;
  float angle;
  float sf; // Scale factor for consistent sizing

  Blower(PVector position, float scaleFactor) {
    this.position.set(position);
    initPosition.set(position);
    this.sf = scaleFactor;
    blower = loadImage("blower.png");
    angle = 0;
  }

// ----- RENDERING & UPDATING ------

  void display() {
    pushMatrix();
    translate(position.x, position.y);
    rotate(angle);
    image(blower, 0, 0, 45 * sf, 110 * sf);
    popMatrix();
  }

  void update(PVector armTarget) {
    if (dragging) {
      position.set(armTarget);
    }
  }

// ----- INTERACTION -----

  void handleMouseDragged() {
    if (dragging) {
      angle = 2.4 * HALF_PI;
    }
  }

  // Checks if mouse is over the blower
  boolean isMouseOver(float mx, float my) {
    return dist(mx, my, position.x, position.y) < 60 * sf;
  }

  // Checks if blower is pressed
  void handleMousePressed(float mx, float my) {
    if (isMouseOver(mx, my)) {
      dragging = true;
    }
  }

  // Reset to initial position when released
  void handleMouseReleased() {
    dragging = false;
    angle = 0; 
    position.set(initPosition);
  }
}
