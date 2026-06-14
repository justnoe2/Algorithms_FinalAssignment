// ------ Paper Plane Throwing ------

class Catapult {
  Arm arm; 
  Ball ball; // Paper plane
  PVector pivot;

  Catapult(Arm arm, Ball ball) {
    this.arm = arm;
    this.ball = ball;
    // The shoulder acts as the secondary pivot point for the sling
    this.pivot = arm.shoulder.copy();  // The pivot is the shoulder of the arm
  }

  // ----- RENDERING -----
  void render() {
    if (ball.inCatapult) {
      stroke(200, 100);
      strokeWeight(4);
      line(pivot.x, pivot.y, arm.target.x, arm.target.y);
      noStroke();
    }
  }

  // ----- MOUSE HANDLING -----
  void handleMouseReleased() {
    if (ball.inCatapult) {
      ball.launch(arm.target, pivot);
    }
  }
}
