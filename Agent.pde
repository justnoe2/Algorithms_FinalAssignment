// ----- Bird from Flock -----
class Agent {
  PVector position, velocity, acceleration;
  float r; // radius
  float maxforce, maxspeed;
  PImage imgUp, imgDown; 
  float flapTimer = 0; // Timer for flap animation
  boolean isUp = true;
  float sf; // scale factor

  Agent(float x, float y, float scaleFactor) {
    acceleration = new PVector(0, 0);
    velocity = PVector.random2D();
    position = new PVector(x, y);
    sf = scaleFactor;
    r = 3.0 * sf;
    maxspeed = 2; 
    maxforce = 0.03;
    imgUp = loadImage("bird-up.png");
    imgDown = loadImage("bird-down.png");
    flapTimer = random(25); 
  }

  // MAIN LIFE CYCLE FUNCTION FOR EACH BIRD
  void run(ArrayList<Agent> agents, BubbleSystem bsys, Mountain mountain, float dt) {
    
    // Flocking behavior
    flock(agents);

    // Avoid bubbles
    avoidBubbles(bsys);
    
    // Check for collision with mountain and handle bounce
    if (isCollidingWithMountain(mountain)) {
      handleMountainBounce(mountain);
    }
    
    // Update position and render
    update(dt);
    borders(); // Handle screen wrapping and boundaries
    render();
  }

  // ------ INTERACTION WITH MOUNTAIN ------

  // COLLISION DETECTION AND RESPONSE WITH MOUNTAIN
  boolean isCollidingWithMountain(Mountain mountain) {
    float mHeight = mountain.getHeightAt(position.x, mountain.currentXoff);
    return position.y > mHeight;
  }

  // NORMALISED VECTOR CALCULATION FOR MOUNTAIN SURFACE
  PVector getMountainNormal(Mountain mountain) {
    float delta = 2.0; 
    float x1 = max(0, position.x - delta); // Left edge boundary check
    float x2 = min(width, position.x + delta); // Right edge boundary check
    
    float y1 = mountain.getHeightAt(x1, mountain.currentXoff); 
    float y2 = mountain.getHeightAt(x2, mountain.currentXoff);
    
    PVector tangent = new PVector(x2 - x1, y2 - y1);
    tangent.normalize(); // Tangent vector along the mountain surface
    
    PVector normal = new PVector(tangent.y, -tangent.x);
    normal.normalize(); // Normal vector perpendicular to the tangent
    return normal;
  }

  // BOUNCE RESPONSE CALCULATION BASED ON MOUNTAIN NORMAL
  void handleMountainBounce(Mountain mountain) {
    PVector normal = getMountainNormal(mountain);
    float dot = velocity.dot(normal); // Dot product to determine if moving into the mountain
    
    // Reflect velocity if moving into the mountain
    if (dot < 0) {
      PVector reflection = PVector.mult(normal, 2 * dot);
      velocity.sub(reflection);
      velocity.mult(0.9); // Energy loss
    }
    
    // Position correction
    position.y = mountain.getHeightAt(position.x, mountain.currentXoff) - 2.0;
  }

// ------ INTERACTION WITH BUBBLES ------

  // AVOID BUBBLES
  void avoidBubbles(BubbleSystem bsys) {
    // If no bubble system or bubbles, skip
    if (bsys == null || bsys.bubbles == null) return;

    for (Bubble b : bsys.bubbles) {
      if (b.isDead()) continue;
      
      if (isNearBubble(b)) {
        applyForce(calculateSteerFromBubble(b));
      }
    }
  }

  // CHECK PROXIMITY TO BUBBLE
  boolean isNearBubble(Bubble b) {
    float d = PVector.dist(position, b.position);
    float safeDistance = (b.size / 2.0) + 20.0; // Safe distance based on bubble size and an additional buffer
    return d < safeDistance;
  }

  // STEERING FORCE CALCULATION BASED ON BUBBLE POSITION
  PVector calculateSteerFromBubble(Bubble b) {
    PVector steer = PVector.sub(position, b.position); // Steer away from bubble
    steer.normalize();
    steer.mult(maxspeed * 5.0); // Stronger force to quickly move away from bubble
    steer.sub(velocity);
    steer.limit(maxforce * 10);
    return steer;
  }

  void applyForce(PVector force) {
    acceleration.add(force);
  }

// ------ FLOCKING BEHAVIOR: SEPARATION, ALIGNMENT, COHESION ------

  // FLOCKING BEHAVIOR CALCULATION
  void flock(ArrayList<Agent> agents) {
    PVector sep = separate(agents);
    PVector ali = align(agents);
    PVector coh = cohesion(agents);
    
    sep.mult(1.5); // Separation weight
    ali.mult(1.0); // Alignment weight
    coh.mult(1.0); // Cohesion weight
    
    applyForce(sep);
    applyForce(ali);
    applyForce(coh);
  }

  // SEEKING BEHAVIOR FOR COHESION AND ALIGNMENT
  PVector seek(PVector target) {
    PVector desired = PVector.sub(target, position);
    desired.normalize(); 
    desired.mult(maxspeed);
    PVector steer = PVector.sub(desired, velocity);
    steer.limit(maxforce);
    return steer;
  }

// ------ MOVEMENT AND RENDERING ------

  // UPDATE POSITION BASED ON VELOCITY AND ACCELERATION
  void update(float dt) {
    velocity.add(PVector.mult(acceleration, dt)); 
    velocity.limit(maxspeed);
    position.add(PVector.mult(velocity, dt));
    acceleration.mult(0); // Reset acceleration
    
    flapTimer += dt; 
    if (flapTimer > 15) { // Toggle flap state every 15 frames
      isUp = !isUp;
      flapTimer = 0;
    }
  }

  // RENDER BIRD
  void render() {
    pushMatrix();
    translate(position.x, position.y); 
   
    if (velocity.x > 0) {
      scale(-1, 1); // Flip horizontally when moving right
    }
    imageMode(CENTER); 
    if (isUp) {
      image(imgUp, 0, 0, 20 * sf, 10 * sf);
    } else {
      image(imgDown, 0, 0, 20 * sf, 10 * sf);
    }
    imageMode(CORNER);
    popMatrix();
  }

// ------ SCREEN BOUNDARY HANDLING ------

  // HANDLE SCREEN WRAPPING
  void borders() {
    // Horizontal wrapping
    float margin = 40 * sf;
    if (position.x < -margin) position.x = width + margin;
    if (position.x > width + margin) position.x = -margin;

    // Top boundary bounce
    if (position.y < 0) {
      position.y = 0;
      velocity.y *= -1;
    }
    
    // Bottom boundary is handled by bounceOffMountain
  }

  PVector separate (ArrayList<Agent> agents) {
    float desiredseparation = 25.0f * sf;
    PVector steer = new PVector(0, 0, 0);
    int count = 0;
    for (Agent other : agents) {
      float d = PVector.dist(position, other.position);
      if ((d > 0) && (d < desiredseparation)) {
        PVector diff = PVector.sub(position, other.position);
        diff.normalize();
        diff.div(d);
        steer.add(diff);
        count++;
      }
    }
    if (count > 0) {
      steer.div((float)count);
    }
    if (steer.mag() > 0) {
      steer.normalize();
      steer.mult(maxspeed);
      steer.sub(velocity);
      steer.limit(maxforce);
    }
    return steer;
  }

  // ------ FLOCKING BEHAVIOR: ALIGNMENT AND COHESION -----

  PVector align (ArrayList<Agent> agents) {
    float neighbordist = 50.0; // Distance to consider for alignment
    PVector sum = new PVector(0, 0); // Start with empty vector to accumulate velocities
    int count = 0; // Count of nearby agents
    for (Agent other : agents) {
      float d = PVector.dist(position, other.position);
      if ((d > 0) && (d < neighbordist)) {
        sum.add(other.velocity); // Sum velocities of nearby agents
        count++;
      }
    }
    // Calculate average velocity
    if (count > 0) {
      sum.div((float)count);
      sum.normalize();
      sum.mult(maxspeed);
      PVector steer = PVector.sub(sum, velocity);
      steer.limit(maxforce);
      return steer;
    } else {
      return new PVector(0, 0);
    }
  }

  PVector cohesion (ArrayList<Agent> agents) {
    float neighbordist = 50.0;
    PVector sum = new PVector(0, 0); // Start with empty vector to accumulate positions
    int count = 0;
    for (Agent other : agents) {
      float d = PVector.dist(position, other.position);
      if ((d > 0) && (d < neighbordist)) {
        sum.add(other.position);
        count++;
      }
    }
    // Calculate average position and seek towards it
    if (count > 0) {
      sum.div(count);
      return seek(sum);
    } else {
      return new PVector(0, 0);
    }
  }
}

  
