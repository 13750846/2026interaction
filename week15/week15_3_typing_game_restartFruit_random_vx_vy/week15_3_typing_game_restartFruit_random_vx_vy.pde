// week15_3_typing_game_restartFruit_random_vx_vy
// 修改自 week15_2_typing_game_gravity_vy_098
void setup(){
  size(600,500);
}
float fruitX = 100, fruitY = 400, vx = 6, vy = -25;
void draw(){
  background(0);
  fill(#FC1414);
  fruitX += vx;
  fruitY += vy;
  vy += 0.98;
  ellipse(fruitX, fruitY, 60, 60);
  if (fruitY > 500+30) restartFruit();
}
void restartFruit(){
  fruitX = random(100,500);
  fruitY = 500+30;
  vx = random(3, 6);
  if(fruitX > 300)vx = -vx;
  vy = random(-24,-30);
}
