// ------ Flock of Birds ------
class Flock {
  Agent[] birds;

  Flock(int birdCount, float scaleFactor) {
    birds = new Agent[birdCount];
    for (int i = 0; i < birdCount; i++) {
        birds[i] = new Agent(random(width), random(height * 0.7), scaleFactor); // Spread birds across the upper 70% of the screen
    }
  }

// ----- UPDATE & RENDER -----
  void run(Mountain mountain, BubbleSystem bsys, float dt) {
    ArrayList<Agent> birdList = new ArrayList<Agent>();
    for (Agent b : birds) birdList.add(b);

    for (int i = 0; i < birds.length; i++) {
     birds[i].run(birdList, bsys, mountain, dt);
   }
  }
}
