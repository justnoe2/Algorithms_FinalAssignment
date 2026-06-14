// ----- Cloud in the background -----
class Cloud {
  PVector position;
  float w = 150; // Width of the cloud
  float h = 100; // Height of the cloud
  color cloudColor = color(255, 255, 255);
  float timeOffset; 
  float t; // Time variable for noise
  float sf; // Scale factor for consistent sizing


  Cloud(float x, float y, float scaleFactor) {
    position = new PVector(x, y);
    this.sf = scaleFactor;
    timeOffset = random(1000);
    t = timeOffset;
    w *= sf;
    h *= sf;
  }

  // ----- RENDERING & UPDATING -----
  void display() {
    noStroke();
    fill(cloudColor);
    
    // Cloud shape made of ellipses that shift slightly over time
    float dx1 = map(noise(t), 0, 1, -10 * sf, 10 * sf);
    float dy1 = map(noise(t + 10), 0, 1, -5 * sf, 5 * sf);
    ellipse(position.x - (30 * sf) + dx1, position.y + (10 * sf) + dy1, (80 * sf) + dx1, (60 * sf) + dy1);
    
    float dx2 = map(noise(t + 20), 0, 1, -10 * sf, 10 * sf);
    float dy2 = map(noise(t + 30), 0, 1, -5 * sf, 5 * sf);
    ellipse(position.x + (30 * sf) + dx2, position.y + (10 * sf) + dy2, (80 * sf) + dx2, (60 * sf) + dy2);
    
    float dx3 = map(noise(t + 40), 0, 1, -8 * sf, 8 * sf);
    float dy3 = map(noise(t + 50), 0, 1, -10 * sf, 10 * sf);
    ellipse(position.x + dx3, position.y - (15 * sf) + dy3, (70 * sf) + dx3, (50 * sf) + dy3);
  }

  void update(float dt) {
    t += 0.02 * dt;
  }
}
