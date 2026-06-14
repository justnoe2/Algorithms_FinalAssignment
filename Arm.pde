// ------ Arm from Girl ------

class Arm {
  PVector shoulder, target;
  float upperArmLen = 110; 
  float lowerArmLen = 100;
  color armColor = #C65F40; 
  PVector restPosition; 
  float sf; // Scale factor for arm size and interaction radius
  PImage handOpen, handClosed;

  Arm(float x, float y, float scaleFactor) {
    this.sf = scaleFactor;
    shoulder = new PVector(x, y);
    restPosition = new PVector(width * 0.675, height * 0.671); 
    target = restPosition.copy();
    
    // Scale arm segments
    upperArmLen *= sf;
    lowerArmLen *= sf;

    handOpen = loadImage("hand-open.png");
    handClosed = loadImage("hand-closed.png");
  }

// ------ ARM MOVEMENT & RENDERING -----

  void update(PVector mousePos) {
    target.set(mousePos); 
    
    float d = PVector.dist(shoulder, target); // Distance from shoulder to target
    float maxReach = (upperArmLen + lowerArmLen) * 0.99; 
    
    // Constraint to prevent the arm from over-extending
    if (d > maxReach) {
        PVector dir = PVector.sub(target, shoulder);
        dir.setMag(maxReach); 
        target = PVector.add(shoulder, dir);
    }

    // Constraint to prevent the arm from collapsing into the shoulder (too close)
    float minReach = 45 * sf;
    if (d < minReach) {
        PVector dir = PVector.sub(target, shoulder);
        // If cursor is exactly on shoulder, push slightly away to maintain a valid vector
        if (dir.mag() == 0) dir.set(1, 0); 
        dir.setMag(minReach);
        target = PVector.add(shoulder, dir);
    }
  }
  
  void render() {
    float handLengthOffset = 30 * sf;
    
    // Visuals for the arm
    PVector directionToShoulder = PVector.sub(shoulder, target);
    directionToShoulder.setMag(handLengthOffset);
    PVector armEndPoint = PVector.add(target, directionToShoulder);
    
    float armDistance = PVector.dist(shoulder, armEndPoint);
    
    // Calculate angle for elbow
    float a = lowerArmLen;
    float b = upperArmLen;
    float c = armDistance;
    
    float cosAngle1 = (b*b + c*c - a*a) / (2 * b * c);
    float angle1 = acos(constrain(cosAngle1, -1, 1));
    
    float baseAngle = atan2(armEndPoint.y - shoulder.y, armEndPoint.x - shoulder.x);
    
    PVector elbow = new PVector(
      shoulder.x + cos(baseAngle - angle1) * upperArmLen,
      shoulder.y + sin(baseAngle - angle1) * upperArmLen
    );
    
    // Calculate angle for hand rotation (along the lower arm direction)
    float handRotation = atan2(armEndPoint.y - elbow.y, armEndPoint.x - elbow.x);

    pushMatrix();
    translate(target.x, target.y);
    rotate(handRotation + HALF_PI); // Apply arm direction & rotation 
    imageMode(CENTER);
    
    float handSize_open = 65 * sf;
    float handSize_closed = 55 * sf;
    
    // Visuals for the hand
    float perpendicularOffset = 18 * sf; 
    
    if (mousePressed) {
      image(handClosed, perpendicularOffset, 0, handSize_closed, handSize_closed);
    } else {
      image(handOpen, perpendicularOffset, 0, handSize_open, handSize_open);
    }
    popMatrix();

    // Arm segments
    stroke(armColor);
    strokeWeight(40 * sf);
    line(shoulder.x, shoulder.y, elbow.x, elbow.y);
    line(elbow.x, elbow.y, armEndPoint.x, armEndPoint.y);
    noStroke();
    
    imageMode(CORNER);
  }
}
    
