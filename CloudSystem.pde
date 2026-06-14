// ----- Group of clouds in the background -----
class CloudSystem {
  Cloud[] clouds;
  float sf;

  CloudSystem(int cloudCount, float scaleFactor) {
    this.sf = scaleFactor;
    clouds = new Cloud[cloudCount];
    for (int i = 0; i < cloudCount; i++) {
      // Spread clouds across the top portion of the screen
      clouds[i] = new Cloud(random(width * 1.2) - (width * 0.1), random(height * 0.3), sf);
    }
  }

// ----- RENDERING & UPDATING -----
  void run(float dt) {
    for (Cloud c : clouds) {
      c.update(dt);
      c.display();
    }
  }
}
