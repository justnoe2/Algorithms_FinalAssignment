// ------ Soap Bubble ------
class Bubble {
  PVector position = new PVector();
  PVector speed = new PVector();
  float lifetime = 255;
  PImage image;
  int size;

  Bubble(PVector position, PVector speed, int size, PImage img) {
    this.position.set(position);
    this.speed.set(speed);
    this.lifetime = random(100, 255);
    this.image = img;
    this.size = size;
  }

// ----- RENDERING & UPDATING -----

  void render() {
    tint(255, 100);
    image(image, position.x, position.y, size, size);
    noTint();
  }


  void run(float dt) {
    update(dt);
    if (!isDead()) { // Only render if bubble is still alive
      render();
    }
  }

  void update(float dt) {
    position.add(PVector.mult(speed, dt));
    lifetime -= dt; // Decrease lifetime over time
  }

 // ----- LIFETIME CHECK -----
  boolean isDead() {
    return lifetime < 0;
  }
}
