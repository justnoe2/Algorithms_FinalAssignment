// ----- Guys sleeping head "dropping" system -----
class HeadNodSystem {
  MSDS_Segment[] segments;
  PVector basePosition; 
  float sf; // Scale factor for consistent sizing
  PImage headImg; 
  float hitTime = -10; // Time when the head was last hit
  boolean isBeingHit = false; // Prevent multiple triggers per frame

  HeadNodSystem(PVector pos, int numSegments, float scaleFactor) {
    this.basePosition = pos;
    this.sf = scaleFactor;
    this.segments = new MSDS_Segment[numSegments];
    this.headImg = loadImage("boy-head.png"); 

    float totalLength = 80 * sf; 
    float segmentLength = totalLength / numSegments;
    
    for (int i = 0; i < numSegments; i++) {
      // Inertia = 1
      // Spring constant = 0.1
      // Damping = 0.1 
      segments[i] = new MSDS_Segment(1, segmentLength, 0.1, 0.1);
      
      // Set initial angle to 70 degrees 
      segments[i].angle = 1.1 / numSegments; 
      segments[i].targetAngle = 1.1 / numSegments;
    }
  }

// ----- UPDATE  -----
  void update(float dt) {
    float velocityFromBelow = 0; 
    // Update each segment based on the velocity from the segment below
    for (int i = 0; i < segments.length; i++) {
        segments[i].update(velocityFromBelow, dt);
        velocityFromBelow = segments[i].angularVelocity;
    }
  }

// ---- COLLISION DETECTION -----

  PVector getHeadPosition() {
    PVector headPos = basePosition.copy();
    float totalAngle = 0;
    for (int i = 0; i < segments.length; i++) {
      totalAngle += segments[i].angle;
      headPos.x += sin(totalAngle) * segments[i].segmentLength; // Move along the x-axis based on the angle
      headPos.y -= cos(totalAngle) * segments[i].segmentLength; // Move along the y-axis based on the angle
    }
    return headPos;
  }

  // Checks if paper plane is colliding with the head
  boolean isPointColliding(PVector point) {
    PVector headPos = getHeadPosition();
    return dist(point.x, point.y, headPos.x, headPos.y) < 80 * sf;
  }

  // Triggers oscillation when collision
  void checkCollision(Ball paperPlane) {
    if (isPointColliding(paperPlane.location)) {
      if (!isBeingHit) { 
        float impulseX = paperPlane.velocity.x * 5.0; 
        segments[segments.length-1].applyImpulse(impulseX); // Apply impulse to the top segment
        isBeingHit = true; 
      }
    } else {
      isBeingHit = false;
    }
  }

  // ----- RENDERING -----
  void render() {
    pushMatrix();
    translate(basePosition.x, basePosition.y);
    
    for (int i = 0; i < segments.length; i++) {
      // Constraint to prevent 360 rotation glitch
      segments[i].angle = constrain(segments[i].angle, -HALF_PI, HALF_PI);
      
      rotate(segments[i].angle);
      
      translate(0, -segments[i].segmentLength);
      
      // If topmost segment, draw the head
      if (i == segments.length - 1) {
        pushMatrix();
        // Adjust head position and scale
        imageMode(CENTER);
        image(headImg, 0, -20 * sf, 124 * sf, 140 * sf);
        popMatrix();
      }
    }
    popMatrix();
    imageMode(CORNER);
  }
}

// ----- MSDS Physics Segment Class -----
class MSDS_Segment {
  float segmentLength;
  float mass;
  float damping;
  float springConstant;
  float targetAngle = 0;
  
  float angularVelocity = 0;
  float angle = 0;

  MSDS_Segment(float m, float l, float s, float d) {
    this.mass = m;
    this.segmentLength = l;
    this.springConstant = s;
    this.damping = d;
  }

  // MSDS PHYSICS UPDATE 
  void update(float velocityFromBelow, float dt) {
    // Relative velocity to the base
    float relVel = angularVelocity - velocityFromBelow; 
    
    // Torque = -k*(angle - target) - c*velocity
    float torque = (-springConstant * (angle - targetAngle)) + (-damping * relVel);
    
    // a = T / m
    float angularAcc = torque / mass;
    
    // v = v + a*dt
    angularVelocity += angularAcc * dt;
    
    // p = p + v*dt
    angle += (angularVelocity - velocityFromBelow) * dt;
    
    angle = constrain(angle, -HALF_PI, HALF_PI);
  }

  void applyImpulse(float j) {
    angularVelocity += j;
  }

  void setInitialState(float a, float v) {
    angle = a;
    angularVelocity = v;
  }
}



