int txt_x, txt_y, txt_padding, num_lines;
int btn_x, btn_y;
int current_gen;
Population population;
boolean max_gen;

void setup(){
  size(800, 800);
  population = new Population();
  txt_x = 15;
  txt_y = 175;
  txt_padding = 50;
  num_lines = 5;
  current_gen = 1;
  max_gen = false;
}

void draw(){
  background(0);
  fill(255);
  textSize(15);
  text("Current generation: " + current_gen, txt_x, 50);
  text("Population size: " + population.pop.length, txt_x, 100);
  draw_sentences();
}

void draw_sentences(){ 
  for(int i=0; i<num_lines; i++){
    Individual ind = population.pop[i];
    text(ind.sentence_str + " (fitness: " + ind.fitness + ")", txt_x, txt_y + (txt_padding * i)); 
  }
}

void keyPressed(){
  if(key == ' '){
    if(population.pop.length >= num_lines * 2){ // *2 since each of the new generation will need 2 parents to choose from
      population.pop = population.breed();
      current_gen++;
    }
    else{
      max_gen = true;
    }
  }
}
