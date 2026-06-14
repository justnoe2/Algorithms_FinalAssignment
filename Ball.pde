// ------ Paper Plane for Catapult ------
class Ball {
  PVector location = new PVector();
  PVector velocity = new PVector();
  PVector initLocation = new PVector();
  PVector acceleration = new PVector();
  PImage image;
  boolean inCatapult = false;
  boolean isStatic = true;
  float sf; // scale factor for sizing

  Ball(PVector location, PVector velocity, float scaleFactor) {
    this.location.set(location);
    this.velocity.set(velocity);
    this.acceleration.set(0, 0.5); // "Gravity" for the plane
    this.initLocation.set(location.copy());
    this.sf = scaleFactor;
    image = loadImage("plane.png");
  }

// ------ RENDERING & UPDATING ------

  void update(PVector armTarget, float dt) {
    if (inCatapult) {
      location.set(armTarget); // Follow the arm's target while in catapult
    }
    
    if(!inCatapult && !isStatic) {
      // Lift is proportional to horizontal speed
      float liftMultiplier = 0.015;
      float lift = abs(velocity.x) * liftMultiplier;
      
      velocity.y += (acceleration.y - lift) * dt;
      
      // Damping (Drag)
      velocity.x *= pow(0.99, dt);
      
      location.add(PVector.mult(velocity, dt));
      
      // Off-screen reset logic
      float marginX = 100;
      float marginYBottom = 100;
      float marginYTop = 500;
      
      if (location.x < -marginX || location.x > width + marginX || 
          location.y > height + marginYBottom || location.y < -marginYTop) {
        reset();
      }
    }
  }

  void render() {
    pushMatrix();
    translate(location.x, location.y);
    
    // Rotate plane to point in the direction of movement, but only if moving
    float angle;
    if (inCatapult) {
      angle = 0; 
    } else if (!isStatic) {
      angle = atan2(-velocity.y, -velocity.x); 
    } else {
      angle = 0;
    }
    
    rotate(angle);
    imageMode(CENTER);
    image(image, 0, 0, 90 * sf, 60 * sf);
    imageMode(CORNER);
    popMatrix();
  }

  // Reset to initial position
  void reset() {
    this.location.set(initLocation);
    this.velocity.set(0, 0);
    inCatapult = false;
    isStatic = true;
  }

// ------ INTERACTION ------

  void launch(PVector target, PVector pivot) {
    if (inCatapult) { 
      PVector launchVec = PVector.sub(pivot, target); // Velocity based on distance from arm target to pivot
      launchVec.mult(0.3); 
      
      if (launchVec.x > 0) launchVec.x *= -1;
      
      this.velocity.set(launchVec);
      this.inCatapult = false;
    }
  }

  // Checks if the mouse is over paper plane
  boolean isMouseOver(float mx, float my) {
    float hitRadius = 25.0 * sf;
    return dist(mx, my, location.x, location.y) < hitRadius;
  }

 // If clicked on, enter catapult mode
  void handleMousePressed(float mx, float my) {
    if (isStatic && isMouseOver(mx, my)) {
      isStatic = false;
      inCatapult = true;
    }
  }

  void setVelocity(PVector velocity) {
    this.velocity.set(velocity);
  }

  void setAcceleration(PVector acceleration) {
    this.acceleration.set(acceleration);
  }
}
