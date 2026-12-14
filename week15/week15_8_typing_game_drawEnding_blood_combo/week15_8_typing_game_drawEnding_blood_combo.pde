// week15_8_typing_game_drawEnding_blood_combo
// 修改自 week15_7_typing_game_blood_bar_countDown_green
void setup(){
  size(600,500);
  restartFruit();
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw(){
  if(state==0) drawWaiting();
  if(state==1) drawGame();
  if(state==2) drawEnding();
}
int state = 0;
void drawEnding(){
  if blood<=0){
    background(0);
    fill(255,0,0);
    textAlign(CENTER,CENTER);
    text("You Lose!",300,250);
  }
  if(combo >=5){
    
  }
}
void drawWaiting(){
  background(#FFFFF2);
  fill(#1477FC);
  textSize(30);
  text("Please change BoPoMoFo to English",50, 200);
  text("Then ENTER the game",50,300);
  if (keyPressed && (key==ENTER || key==RETURN)) state = 1;
}
int blood = 10;
int countDown = 0;
void drawGame(){
  if(countDown > 0){
    countDown--;
    background(#23FC14);
  }else background(0);
  rect(0,0,60*blood,50);
  fill(#FC1414);
  fruitX += vx;
  fruitY += vy;
  vy += 0.98;
  ellipse(fruitX, fruitY, 60, 60);
  fill(255,255,0);
  textSize(60);
  text(fruitC, fruitX,fruitY);
  if (fruitY > 500+30){
    blood--;
    background(255,255,0);
    restartFruit();
  }
  if(keyPressed && key == fruitC) {
  countDown = 60;
  if(blood<10)blood++;
  background(0,255,0);
  restartFruit();
  }
}
char fruitC;
void restartFruit(){
  String alphabet = "abcdefghijklmnopqrstuvwxyz;";
  fruitC = alphabet.charAt(int(random(alphabet.length())));
  fruitX = random(100,500);
  fruitY = 500+30;
  vx = random(3, 6);
  if(fruitX > 300)vx = -vx;
  vy = random(-24,-30);
}
