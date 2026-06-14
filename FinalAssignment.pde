
//  * Final Assignment: Interactive Train Scene
//  * Course: Algorithms
//  * Author: Noemi Truran - s3689301


// --- Global Constants & Parameters ---
final float REFERENCE_WIDTH = 1000.0;
final float REFERENCE_HEIGHT = 700.0;
final int BIRD_COUNT = 35;
final int CLOUD_COUNT = 4;
final int NECK_SEGMENTS = 3;
final int BUBBLE_COUNT = 20;
final color BG_COLOR = #A1C8DB;
final color MOUNTAIN_LOW_COLOR = #506734;
final color MOUNTAIN_HIGH_COLOR = #667535;

// --- Global Classes ---
PImage backgroundImage, blowerHolderImage;
Mountain lowMountain, highMountain;
Blower blower;
Arm arm;
BubbleSystem bubbleSystem;
Ball paperPlane;
Catapult catapult;
Mug coffeeMug;
Flock birdFlock;
CloudSystem cloudSystem;
HeadNodSystem noddingHead;

// --- Global Variables ---
float dt = 1.0;
int lastTime;
float scaleFactor = 1.0;

void setup() {
  size(1000, 700);
  pixelDensity(1);
  initializeSystem();
}

// INITIALIZATION & SCALING FUNCTIONS
void initializeSystem() {
  scaleFactor = min(width / REFERENCE_WIDTH, height / REFERENCE_HEIGHT);
  lastTime = millis();
  
  // Load images
  backgroundImage = loadImage("train_background.png");
  backgroundImage.resize(width, height);
  blowerHolderImage = loadImage("blower_holder.png");
  
  // Initialization using relative coordinates
  blower = new Blower(new PVector(width * 0.6, height * 0.514), scaleFactor);
  lowMountain = new Mountain(20.0, MOUNTAIN_LOW_COLOR, height * 0.857, scaleFactor);
  highMountain = new Mountain(20.0, MOUNTAIN_HIGH_COLOR, height * 0.714, scaleFactor);
  arm = new Arm(width * 0.82, height * 0.543, scaleFactor); 
  bubbleSystem = new BubbleSystem(blower.initPosition, BUBBLE_COUNT, scaleFactor);
  paperPlane = new Ball(new PVector(width * 0.68, height * 0.728), new PVector(0, 0), scaleFactor);
  catapult = new Catapult(arm, paperPlane);
  coffeeMug = new Mug(width * 0.65, height * 0.671, scaleFactor);
  birdFlock = new Flock(BIRD_COUNT, scaleFactor);
  cloudSystem = new CloudSystem(CLOUD_COUNT, scaleFactor);
  noddingHead = new HeadNodSystem(new PVector(width * 0.18, height * 0.52), NECK_SEGMENTS, scaleFactor);
}

// MAIN DRAW LOOP
void draw() {
  updateTimestep();
  renderScene();
}

// RENDERING AND UPDATE FUNCTIONS
void renderScene() {
  background(BG_COLOR);
  
  // 1. Far Background
  highMountain.display(10);
  lowMountain.display(5);
  cloudSystem.run(dt);

  // 2. Midground Systems
  birdFlock.run(lowMountain, bubbleSystem, dt);
  bubbleSystem.update(blower.position, dt);
  bubbleSystem.render();
  image(backgroundImage, 0, 0);

  // 3. Foreground Interactive Objects
  blower.update(arm.target);
  blower.display();
  image(blowerHolderImage, width * 0.6, height * 0.514, 45 * scaleFactor, 110 * scaleFactor);
  
  coffeeMug.displaySplash();
  coffeeMug.display();

  noddingHead.checkCollision(paperPlane);
  noddingHead.update(dt);
  noddingHead.render();

  paperPlane.render();
  paperPlane.update(arm.target, dt);

  arm.render();
  arm.update(new PVector(mouseX, mouseY));

}

// CALCULATE DELTA TIME FOR FRAME RATE INDEPENDENCE
void updateTimestep() {
  int currentTime = millis();
  dt = (currentTime - lastTime) / (1000.0 / 60.0);
  lastTime = currentTime;
  if (dt > 2.0) dt = 1.0; 
}

// EVENT HANDLING FUNCTIONS
void mouseDragged() {
  blower.handleMouseDragged();
}

void mousePressed() {
  blower.handleMousePressed(mouseX, mouseY);
  paperPlane.handleMousePressed(mouseX, mouseY);
  coffeeMug.handleMousePressed(mouseX, mouseY);
}

void mouseReleased() {
  blower.handleMouseReleased();
  catapult.handleMouseReleased();
}