// week15_6_typing_game_correct_green_bad_red
// 修改自 week15_5_typing_game_drawWaiting_wait_for ENTER_to_start
void setup(){
  size(600,500);
  restartFruit();
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw(){
  if(state==0) drawWaiting();
  if(state==1) drawGame();
}
int state = 0;
void drawWaiting(){
  background(#FFFFF2);
  fill(#1477FC);
  textSize(30);
  text("Please change BoPoMoFo to English",50, 200);
  text("Then ENTER the game",50,300);
  if (keyPressed && (key==ENTER || key==RETURN)) state = 1;
}
void drawGame(){
  background(0);
  fill(#FC1414);
  fruitX += vx;
  fruitY += vy;
  vy += 0.98;
  ellipse(fruitX, fruitY, 60, 60);
  fill(255,255,0);
  textSize(60);
  text(fruitC, fruitX,fruitY);
  if (fruitY > 500+30){
    background(255,255,0);
    restartFruit();
  }
  if(keyPressed && key == fruitC) {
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
