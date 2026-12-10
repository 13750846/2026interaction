// ==========================================
// 冰火雙人合作跑酷 - 經典森林神廟第一關完整版
// 修正：方塊加入水平碰牆防穿模、打通第四層往頂層(第五層)的跳躍路線
// ==========================================

Player fireBoy;
Player waterGirl;

ArrayList<Platform> platforms;
ArrayList<HazardPool> pools;
ArrayList<Gem> gems;
ArrayList<PushBox> boxes;

// 兩組核心升降機關（皆支援上下雙向接力）
Lever yellowLeverBottom, yellowLeverTop;
ElevatorPlatform yellowElevator;

PressureButton purpleBtnLeft, purpleBtnRight;
ElevatorPlatform purpleElevator;

GoalDoor fireDoor;
GoalDoor waterDoor;

boolean[] keys = new boolean[256];
boolean[] codedKeys = new boolean[256];

String gameState = "PLAYING";
String failReason = "";
int startTime;

void setup() {
  size(960, 760);
  smooth();
  
  PFont font = createFont("Microsoft JhengHei", 16);
  textFont(font);
  
  initLevel();
}

void initLevel() {
  gameState = "PLAYING";
  failReason = "";
  startTime = millis();
  
  platforms = new ArrayList<Platform>();
  pools = new ArrayList<HazardPool>();
  gems = new ArrayList<Gem>();
  boxes = new ArrayList<PushBox>();
  
  // 1. 四周外牆
  platforms.add(new Platform(0, height - 25, width, 25)); // 底部地面 (y = 735)
  platforms.add(new Platform(0, 0, width, 20));           // 頂部天花板
  platforms.add(new Platform(0, 0, 20, height));          // 左牆
  platforms.add(new Platform(width - 20, 0, 20, height)); // 右牆
  
  // ==========================================
  // 2. 五層地形平台配置
  // ==========================================
  
  // --- 第一層 (底部 y = 735) ---
  platforms.add(new Platform(20, 640, 110, 95));   // 左下角冰娃初始小高台
  platforms.add(new Platform(825, 665, 115, 70));  // 右下角第一階高台
  platforms.add(new Platform(745, 600, 65, 18));   // 右下角第二階懸空跳台
  
  // 底部屬性水池 (寬度 54px)
  pools.add(new HazardPool(478, 723, 54, 12, "FIRE"));  // 底部岩漿池 (紅)
  pools.add(new HazardPool(638, 723, 54, 12, "WATER")); // 底部寒冰池 (藍)
  
  // --- 第二層 (y = 560 ~ 595) ---
  platforms.add(new Platform(20, 560, 390, 22));   // 左側控制桿平台
  platforms.add(new Platform(410, 577, 55, 22));   // 斜坡過渡階梯
  platforms.add(new Platform(465, 595, 245, 22));  // 毒液池所在平台
  pools.add(new HazardPool(565, 583, 54, 12, "POISON")); // 綠色毒液池
  
  // 黃色升降梯 + 上下雙拉桿接力
  yellowElevator    = new ElevatorPlatform(42, 425, 92, 16, 42, 425, 42, 535, color(235, 200, 45));
  yellowLeverBottom = new Lever(265, 546, color(235, 200, 45));
  yellowLeverTop    = new Lever(175, 411, color(235, 200, 45));
  
  // --- 第三層 (y = 425 ~ 455) ---
  platforms.add(new Platform(145, 425, 335, 22));  // 中左長平台
  platforms.add(new Platform(480, 440, 55, 22));   // 斜坡過渡階梯
  platforms.add(new Platform(535, 455, 405, 22));  // 中右長平台
  
  // --- 第四層 (y = 270 ~ 315) ---
  platforms.add(new Platform(20, 305, 465, 22));   // 左側中上平台
  platforms.add(new Platform(485, 270, 145, 57));  // 中央推箱子高台
  platforms.add(new Platform(630, 295, 50, 22));   // 斜坡過渡階梯
  platforms.add(new Platform(680, 315, 135, 22));  // 右側紫色按鈕平台
  
  // 紫色升降梯與雙按鈕接力
  purpleElevator = new ElevatorPlatform(825, 315, 110, 16, 825, 315, 825, 435, color(190, 85, 235));
  purpleBtnLeft  = new PressureButton(275, 413, 44, 12, color(190, 85, 235));
  purpleBtnRight = new PressureButton(735, 303, 44, 12, color(190, 85, 235));
  
  // --- 第五層 (頂層終點門層，縮短起跳跨距讓玩家輕鬆跳上！) ---
  platforms.add(new Platform(20, 225, 115, 80));   // 最左上藍寶石高台 (方塊推至 x=135 緊貼牆邊即可墊高跳上)
  platforms.add(new Platform(205, 165, 85, 22));   // 頂層左側跳台 (拉近距離，從左上高台一跳就能上去！)
  platforms.add(new Platform(315, 175, 370, 22));  // 頂部中央平台
  platforms.add(new Platform(685, 160, 55, 22));   // 終點前小階梯
  platforms.add(new Platform(740, 175, 200, 22));  // 終點門平台
  
  // 3. 可推動的物理方塊 (位於第四層中央高台，往左推落並貼齊左上高台邊緣)
  boxes.add(new PushBox(505, 234, 34, 34));
  
  // 4. 8 顆紅藍寶石
  gems.add(new Gem(505, 685, true));   // 底部岩漿上方紅寶石
  gems.add(new Gem(665, 685, false));  // 底部水池上方藍寶石
  gems.add(new Gem(215, 385, true));   // 第三層左側紅寶石
  gems.add(new Gem(575, 415, false));  // 第三層右側藍寶石
  gems.add(new Gem(78, 190, false));   // 最左上高台藍寶石
  gems.add(new Gem(248, 125, true));   // 頂層左側跳台上方紅寶石
  gems.add(new Gem(460, 135, true));   // 頂部中央紅寶石
  gems.add(new Gem(555, 135, false));  // 頂部中央藍寶石
  
  // 5. 雙人終點門 (右上角：左紅♂、右藍♀)
  fireDoor  = new GoalDoor(765, 107, 46, 68, color(255, 85, 65), true);
  waterDoor = new GoalDoor(835, 107, 46, 68, color(65, 185, 255), false);
  
  // 6. 雙人角色 (20 x 28)
  waterGirl = new Player(65, 610, 20, 28, color(65, 185, 255), false);
  fireBoy   = new Player(148, 705, 20, 28, color(255, 85, 65), true);
}

void draw() {
  drawTempleBackground();
  
  for (Platform p : platforms) p.display();
  
  fireDoor.display(fireBoy);
  waterDoor.display(waterGirl);
  
  if (gameState.equals("PLAYING")) {
    if (yellowLeverBottom.checkToggle(fireBoy, waterGirl)) {
      yellowLeverTop.isOn = yellowLeverBottom.isOn;
    }
    if (yellowLeverTop.checkToggle(fireBoy, waterGirl)) {
      yellowLeverBottom.isOn = yellowLeverTop.isOn;
    }
    yellowElevator.update(yellowLeverBottom.isOn);
    
    boolean purpleActive = purpleBtnLeft.checkPress(fireBoy, waterGirl, boxes) || 
                           purpleBtnRight.checkPress(fireBoy, waterGirl, boxes);
    purpleElevator.update(purpleActive);
    
    for (PushBox b : boxes) {
      b.update(platforms);
    }
    
    fireBoy.update(platforms, boxes, yellowElevator, purpleElevator);
    waterGirl.update(platforms, boxes, yellowElevator, purpleElevator);
    
    for (Gem g : gems) {
      g.checkCollect(fireBoy, waterGirl);
    }
    
    checkHazards();
    
    if (fireDoor.isReached(fireBoy) && waterDoor.isReached(waterGirl)) {
      gameState = "WIN";
    }
  }
  
  yellowLeverBottom.display();
  yellowLeverTop.display();
  yellowElevator.display();
  
  purpleBtnLeft.display();
  purpleBtnRight.display();
  purpleElevator.display();
  
  for (HazardPool pool : pools) pool.display();
  for (PushBox b : boxes) b.display();
  for (Gem g : gems) g.display();
  
  fireBoy.display();
  waterGirl.display();
  
  drawHUD();
  
  if (!gameState.equals("PLAYING")) drawOverlay();
}

void checkHazards() {
  for (HazardPool pool : pools) {
    if (pool.collidesWith(fireBoy)) {
      if (pool.type.equals("WATER")) {
        gameState = "GAMEOVER";
        failReason = "火人掉進寒冰池熄滅了！";
      } else if (pool.type.equals("POISON")) {
        gameState = "GAMEOVER";
        failReason = "火人碰到了劇毒沼澤！";
      }
    }
    if (pool.collidesWith(waterGirl)) {
      if (pool.type.equals("FIRE")) {
        gameState = "GAMEOVER";
        failReason = "冰人掉進岩漿池蒸發了！";
      } else if (pool.type.equals("POISON")) {
        gameState = "GAMEOVER";
        failReason = "冰人碰到了劇毒沼澤！";
      }
    }
  }
}

// ==========================================
// 玩家類別 (包含防穿牆推箱子物理)
// ==========================================
class Player {
  float x, y, w, h;
  float vx, vy;
  float speed = 3.2;
  float jumpForce = -9.2;
  float gravity = 0.46;
  boolean isGrounded = false;
  boolean isFire;
  color col;
  
  Player(float x, float y, float w, float h, color col, boolean isFire) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    this.col = col; this.isFire = isFire;
  }
  
  void update(ArrayList<Platform> plats, ArrayList<PushBox> boxList, ElevatorPlatform e1, ElevatorPlatform e2) {
    boolean left  = isFire ? codedKeys[LEFT]  : (keys['A'] || keys['a']);
    boolean right = isFire ? codedKeys[RIGHT] : (keys['D'] || keys['d']);
    boolean jump  = isFire ? codedKeys[UP]    : (keys['W'] || keys['w']);
    
    vx = 0;
    if (left)  vx = -speed;
    if (right) vx = speed;
    
    if (jump && isGrounded) {
      vy = jumpForce;
      isGrounded = false;
    }
    
    vy += gravity;
    if (vy > 12) vy = 12;
    
    // X 軸移動與碰撞
    x += vx;
    for (Platform p : plats) {
      if (rectOverlap(x, y, w, h, p.x, p.y, p.w, p.h)) {
        if (vx > 0) x = p.x - w;
        else if (vx < 0) x = p.x + p.w;
      }
    }
    
    // 推箱子互動（先移動方塊並檢查方塊是否撞牆，再回推玩家位置，徹底防止穿牆！）
    for (PushBox b : boxList) {
      if (rectOverlap(x, y, w, h, b.x, b.y, b.w, b.h)) {
        if (vx > 0) {
          b.moveX(vx * 0.75, plats);
          x = b.x - w;
        } else if (vx < 0) {
          b.moveX(vx * 0.75, plats);
          x = b.x + b.w;
        }
      }
    }
    
    // Y 軸移動與碰撞
    y += vy;
    isGrounded = false;
    for (Platform p : plats) {
      if (rectOverlap(x, y, w, h, p.x, p.y, p.w, p.h)) {
        if (vy > 0) {
          y = p.y - h;
          vy = 0;
          isGrounded = true;
        } else if (vy < 0) {
          y = p.y + p.h;
          vy = 0;
        }
      }
    }
    // 踩在箱子上墊高跳躍
    for (PushBox b : boxList) {
      if (rectOverlap(x, y, w, h, b.x, b.y, b.w, b.h)) {
        if (vy > 0) {
          y = b.y - h;
          vy = 0;
          isGrounded = true;
        }
      }
    }
    // 踩在升降梯上
    checkElevator(e1);
    checkElevator(e2);
  }
  
  void checkElevator(ElevatorPlatform e) {
    if (rectOverlap(x, y, w, h, e.x, e.y, e.w, e.h)) {
      if (vy >= 0 && y + h - vy <= e.y + 10) {
        y = e.y - h;
        vy = 0;
        isGrounded = true;
      }
    }
  }
  
  void display() {
    pushStyle();
    noStroke();
    fill(col, 55);
    rect(x - 3, y - 3, w + 6, h + 6, 9);
    
    fill(col);
    rect(x, y, w, h, 6);
    
    if (isFire) {
      triangle(x + 2, y + 3, x + w - 2, y + 3, x + w/2, y - 7);
    } else {
      ellipse(x + w/2, y - 2, 13, 10);
    }
    
    float eyeOffset = (vx > 0) ? 2 : (vx < 0 ? -2 : 0);
    fill(255);
    ellipse(x + w * 0.32 + eyeOffset, y + h * 0.38, 5.5, 7);
    ellipse(x + w * 0.68 + eyeOffset, y + h * 0.38, 5.5, 7);
    
    fill(20);
    ellipse(x + w * 0.32 + eyeOffset * 1.2, y + h * 0.38, 2.8, 3.5);
    ellipse(x + w * 0.68 + eyeOffset * 1.2, y + h * 0.38, 2.8, 3.5);
    popStyle();
  }
}

// ==========================================
// 地形、水池、寶石、推箱子與機關類別
// ==========================================
class Platform {
  float x, y, w, h;
  Platform(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  void display() {
    pushStyle();
    fill(128, 122, 76);
    stroke(55, 52, 30);
    strokeWeight(1.5);
    rect(x, y, w, h, 3);
    noStroke();
    fill(62, 142, 46);
    rect(x + 2, y, w - 4, 4, 2);
    popStyle();
  }
}

class HazardPool {
  float x, y, w, h;
  String type;
  color col;
  
  HazardPool(float x, float y, float w, float h, String type) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    this.type = type;
    if (type.equals("FIRE")) col = color(255, 75, 45);
    else if (type.equals("WATER")) col = color(50, 175, 255);
    else col = color(65, 215, 75);
  }
  
  boolean collidesWith(Player p) {
    return rectOverlap(p.x + 5, p.y + 4, p.w - 10, p.h - 4, x, y, w, h);
  }
  
  void display() {
    pushStyle();
    noStroke();
    fill(col, 80);
    rect(x - 2, y - 4, w + 4, h + 4, 4);
    fill(col);
    rect(x, y, w, h, 3);
    fill(255, 160);
    float wave = sin(frameCount * 0.1 + x) * 3;
    rect(x + 6 + wave, y + 2, w - 12, 3, 2);
    popStyle();
  }
}

class Gem {
  float x, y;
  boolean isFire;
  boolean collected = false;
  
  Gem(float x, float y, boolean isFire) {
    this.x = x; this.y = y; this.isFire = isFire;
  }
  
  void checkCollect(Player f, Player w) {
    if (collected) return;
    if (isFire && dist(f.x + f.w/2, f.y + f.h/2, x, y) < 24) collected = true;
    if (!isFire && dist(w.x + w.w/2, w.y + w.h/2, x, y) < 24) collected = true;
  }
  
  void display() {
    if (collected) return;
    pushMatrix();
    translate(x, y + sin(frameCount * 0.08) * 3);
    stroke(255, 220);
    strokeWeight(1.5);
    fill(isFire ? color(255, 50, 45) : color(55, 200, 255));
    quad(0, -11, 10, 0, 0, 11, -10, 0);
    popMatrix();
  }
}

class PushBox {
  float x, y, w, h, vy = 0;
  
  PushBox(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }
  
  // 新增水平移動碰牆檢查，碰到牆壁或高台側面會精準停住、絕不穿牆
  void moveX(float dx, ArrayList<Platform> plats) {
    x += dx;
    for (Platform p : plats) {
      if (rectOverlap(x, y, w, h, p.x, p.y, p.w, p.h)) {
        if (dx > 0) x = p.x - w;
        else if (dx < 0) x = p.x + p.w;
      }
    }
    x = constrain(x, 22, width - 22 - w);
  }
  
  void update(ArrayList<Platform> plats) {
    vy += 0.45;
    y += vy;
    for (Platform p : plats) {
      if (rectOverlap(x, y, w, h, p.x, p.y, p.w, p.h)) {
        if (vy > 0) {
          y = p.y - h;
          vy = 0;
        }
      }
    }
  }
  
  void display() {
    pushStyle();
    fill(175, 175, 175);
    stroke(60);
    strokeWeight(2);
    rect(x, y, w, h, 3);
    fill(235, 195, 50);
    noStroke();
    rect(x, y, 7, 7);
    rect(x + w - 7, y, 7, 7);
    rect(x, y + h - 7, 7, 7);
    rect(x + w - 7, y + h - 7, 7, 7);
    popStyle();
  }
}

class Lever {
  float x, y;
  color col;
  boolean isOn = false;
  int cooldown = 0;
  
  Lever(float x, float y, color col) {
    this.x = x; this.y = y; this.col = col;
  }
  
  boolean checkToggle(Player p1, Player p2) {
    if (cooldown > 0) { cooldown--; return false; }
    if (dist(p1.x + p1.w/2, p1.y + p1.h/2, x, y) < 30 || 
        dist(p2.x + p2.w/2, p2.y + p2.h/2, x, y) < 30) {
      isOn = !isOn;
      cooldown = 35;
      return true;
    }
    return false;
  }
  
  void display() {
    pushStyle();
    fill(col);
    stroke(40);
    strokeWeight(1.5);
    rect(x - 16, y + 6, 32, 8, 3);
    stroke(col);
    strokeWeight(4);
    float angle = isOn ? -PI/4 : PI/4;
    line(x, y + 6, x + sin(angle) * 24, y + 6 - cos(angle) * 24);
    popStyle();
  }
}

class PressureButton {
  float x, y, w, h;
  color col;
  boolean pressed = false;
  
  PressureButton(float x, float y, float w, float h, color col) {
    this.x = x; this.y = y; this.w = w; this.h = h; this.col = col;
  }
  
  boolean checkPress(Player p1, Player p2, ArrayList<PushBox> boxList) {
    boolean p1On = rectOverlap(p1.x, p1.y, p1.w, p1.h + 2, x, y - 4, w, h + 4);
    boolean p2On = rectOverlap(p2.x, p2.y, p2.w, p2.h + 2, x, y - 4, w, h + 4);
    boolean boxOn = false;
    for (PushBox b : boxList) {
      if (rectOverlap(b.x, b.y, b.w, b.h + 2, x, y - 4, w, h + 4)) boxOn = true;
    }
    pressed = (p1On || p2On || boxOn);
    return pressed;
  }
  
  void display() {
    pushStyle();
    fill(50, 55, 65);
    noStroke();
    rect(x - 4, y + h - 4, w + 8, 4, 2);
    fill(col);
    float pressOffset = pressed ? 5 : 0;
    rect(x, y + pressOffset, w, h - pressOffset, 4);
    popStyle();
  }
}

class ElevatorPlatform {
  float x, y, w, h, startX, startY, endX, endY;
  color col;
  
  ElevatorPlatform(float x, float y, float w, float h, float sx, float sy, float ex, float ey, color col) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    startX = sx; startY = sy; endX = ex; endY = ey; this.col = col;
  }
  
  void update(boolean active) {
    float targetX = active ? endX : startX;
    float targetY = active ? endY : startY;
    x = lerp(x, targetX, 0.08);
    y = lerp(y, targetY, 0.08);
  }
  
  void display() {
    pushStyle();
    fill(col);
    stroke(40);
    strokeWeight(2);
    rect(x, y, w, h, 4);
    popStyle();
  }
}

class GoalDoor {
  float x, y, w, h;
  color col;
  boolean forFire;
  
  GoalDoor(float x, float y, float w, float h, color col, boolean forFire) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    this.col = col; this.forFire = forFire;
  }
  
  boolean isReached(Player p) {
    if (p.isFire != forFire) return false;
    float px = p.x + p.w / 2;
    float py = p.y + p.h / 2;
    return (px > x && px < x + w && py > y && py < y + h);
  }
  
  void display(Player targetPlayer) {
    pushStyle();
    boolean active = isReached(targetPlayer);
    
    noStroke();
    fill(col, active ? 130 : 45);
    rect(x - 6, y - 6, w + 12, h + 6, 12, 12, 0, 0);
    
    fill(75, 70, 48);
    stroke(col);
    strokeWeight(active ? 4 : 2);
    rect(x, y, w, h, 8, 8, 0, 0);
    
    noStroke();
    fill(col, active ? 200 : 80);
    rect(x + 8, y + 10, w - 16, h - 10, 6, 6, 0, 0);
    popStyle();
  }
}

boolean rectOverlap(float x1, float y1, float w1, float h1, float x2, float y2, float w2, float h2) {
  return (x1 < x2 + w2 && x1 + w1 > x2 && y1 < y2 + h2 && y1 + h1 > y2);
}

void keyPressed() {
  if (key == CODED) {
    if (keyCode < 256) codedKeys[keyCode] = true;
  } else {
    if (key < 256) keys[key] = true;
  }
  if (key == 'r' || key == 'R') {
    initLevel();
  }
}

void keyReleased() {
  if (key == CODED) {
    if (keyCode < 256) codedKeys[keyCode] = false;
  } else {
    if (key < 256) keys[key] = false;
  }
}

void drawTempleBackground() {
  background(42, 38, 18);
  stroke(30, 27, 12);
  strokeWeight(2);
  for (int y = 0; y < height; y += 32) {
    line(0, y, width, y);
    int offset = (y / 32) % 2 == 0 ? 0 : 32;
    for (int x = offset; x < width; x += 64) {
      line(x, y, x, y + 32);
    }
  }
  
  fill(230, 220, 180);
  textAlign(LEFT, TOP);
  textSize(14);
  text("USE A, W, D TO\nMOVE WATERGIRL...", 140, 600);
  text("...USE ← ↑ → TO\nMOVE FIREBOY", 180, 685);
  
  textAlign(CENTER, TOP);
  text("...NEVER MIX FIRE & WATER !", 585, 650);
}

void drawHUD() {
  pushStyle();
  fill(35, 45, 22);
  stroke(110, 145, 50);
  strokeWeight(3);
  rect(width/2 - 58, 4, 116, 32, 10);
  
  int elapsed = gameState.equals("PLAYING") ? (millis() - startTime) / 1000 : 0;
  int mins = elapsed / 60;
  int secs = elapsed % 60;
  
  fill(255, 220, 75);
  textAlign(CENTER, CENTER);
  textSize(20);
  text(nf(mins, 2) + ":" + nf(secs, 2), width/2, 19);
  
  int collected = 0;
  for (Gem g : gems) if (g.collected) collected++;
  fill(255, 230);
  textSize(14);
  textAlign(LEFT, TOP);
  text("寶石：" + collected + " / " + gems.size() + "   |   按 R 重新開始", 32, 26);
  popStyle();
}

void drawOverlay() {
  pushStyle();
  fill(15, 18, 25, 200);
  rect(0, 0, width, height);
  
  textAlign(CENTER, CENTER);
  if (gameState.equals("WIN")) {
    fill(100, 255, 160);
    textSize(46);
    text("神廟試煉通過！", width / 2, height / 2 - 40);
    
    int collected = 0;
    for (Gem g : gems) if (g.collected) collected++;
    fill(255);
    textSize(20);
    text("共收集 " + collected + " / " + gems.size() + " 顆屬性寶石！", width / 2, height / 2 + 15);
  } else {
    fill(255, 95, 95);
    textSize(46);
    text("挑戰失敗", width / 2, height / 2 - 40);
    
    fill(255);
    textSize(20);
    text(failReason, width / 2, height / 2 + 15);
  }
  
  fill(200, 210, 230);
  textSize(16);
  text("按下 [ R ] 鍵立即重新挑戰", width / 2, height / 2 + 65);
  popStyle();
}
