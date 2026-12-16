import java.util.Arrays;
import java.util.HashSet;

class Population{ 
  HashMap<String, HashSet<String>> files = new HashMap<String, HashSet<String>>(); // maps the loaded files to the keys in file_map
  String[] top_1000_words = loadStrings("../words/top_1000_words.txt"); // keeping an array copy to use for randomly selecting words
  
  HashMap<String, Const> phrase_consts = new HashMap<String, Const>(); 
  Const[] sentence_consts;
  
  StringList chosen_words = new StringList();
  int min_words_line = 5;
  int max_words_line = 8; 
  
  int num_init_pop = 1024;
  Individual[] pop = new Individual[num_init_pop];
  HashSet<Individual> pop_parents = new HashSet<Individual>();
  Population(){
    load_data();
    gen_init_pop();
  }
  
  void load_data(){
    files.put("top 1000", new HashSet<String>(Arrays.asList(top_1000_words)));
    files.put("adj", new HashSet<String>(Arrays.asList(loadStrings("../words/adjectives.txt"))));
    files.put("adv", new HashSet<String>(Arrays.asList(loadStrings("../words/adverbs.txt"))));
    files.put("aux", new HashSet<String>(Arrays.asList(loadStrings("../words/auxiliary_verbs.txt"))));
    files.put("deg", new HashSet<String>(Arrays.asList(loadStrings("../words/degrees.txt"))));
    files.put("det", new HashSet<String>(Arrays.asList(loadStrings("../words/determiners.txt"))));
    files.put("noun", new HashSet<String>(Arrays.asList(loadStrings("../words/nouns.txt"))));
    files.put("prep", new HashSet<String>(Arrays.asList(loadStrings("../words/prepositions.txt"))));
    files.put("pro", new HashSet<String>(Arrays.asList(loadStrings("../words/pronouns.txt"))));
    files.put("verb", new HashSet<String>(Arrays.asList(loadStrings("../words/verbs.txt"))));
    
    Const deg = new Const("deg", true, null);
    Const x_phrase =  new Const("x phrase", true, null); // allows any phrase
    phrase_consts.put("adj", new Const("adj phrase", true, new Const[]{deg, new Const("adj", false, null)}));
    phrase_consts.put("verb", new Const("verb phrase", false, new Const[]{new Const("verb", false, null), x_phrase}));
    phrase_consts.put("adv", new Const("adv phrase", true, new Const[]{deg, new Const("adv", false, null)}));
    phrase_consts.put("prep", new Const("prep phrase", false, new Const[]{new Const("prep", false, null), x_phrase}));
    phrase_consts.put("noun", new Const("noun phrase", false, new Const[]{new Const("det", true, null), phrase_consts.get("adj"), new Const("noun", false, null), x_phrase}));
    sentence_consts = new Const[]{phrase_consts.get("noun"), new Const("aux", true, null), phrase_consts.get("verb")};
  }
  
  Individual[] gen_init_pop(){
    for(int i=0; i<pop.length; i++){
      chosen_words.clear();
      pop[i] = new Individual(files, gen_sentence(), sentence_consts, phrase_consts);
    }
    return sort_pop_by_fitness(pop);
  }
  
  StringList gen_sentence(){
    StringList sentence = new StringList();
    for(int i=0; i<int(random(min_words_line, max_words_line)); i++){
      sentence.append(get_word());
    }
    return sentence;
  }
  
  String get_word(){
    String word = this.top_1000_words[int(random(0, 1000))]; 
    if(!chosen_words.hasValue(word)){
      chosen_words.append(word);
      return word;
    }
    else{
      return get_word();
    }
  }
  
  Individual[] breed(){
    pop_parents.clear();
    int half_pop_size = pop.length / 2;
    Individual[] evolved_pop = new Individual[half_pop_size];
    Individual[] top_half = Arrays.copyOfRange(sort_pop_by_fitness(pop), 0, half_pop_size);
    HashSet<Individual> top_half_set = new HashSet<Individual>(Arrays.asList(top_half)); 
    for(int i=0; i<half_pop_size; i++){
      Individual parent1 = get_parent(top_half);
      Individual parent2 = get_parent(pop);
      float mutate_chance = top_half_set.contains(parent2) ? random(0, 100) : random(0, 10);
      evolved_pop[i] = get_kid(parent1, parent2, mutate_chance);
    }
    return sort_pop_by_fitness(evolved_pop);
  }
  
  Individual[] sort_pop_by_fitness(Individual[] pop){
    Arrays.sort(pop, (a, b) -> Integer.compare(b.fitness, a.fitness));
    return pop;
  }
  
  Individual get_parent(Individual[] choices){
    Individual parent = choices[int(random(0, choices.length))];
    if(!pop_parents.contains(parent)){
      pop_parents.add(parent);
      return parent;
    }
    else{
      // not calling recursively to prevent a stackoverflow error
      for(int i=0; i<choices.length; i++){
        parent = choices[i];
        if(!pop_parents.contains(parent)){
          return parent;
        }
      }
      return choices[int(random(0, choices.length))]; 
    }
  }
  
  Individual get_kid(Individual parent1, Individual parent2, float mutate_chance){
    StringList sentence = get_parent_words(parent1, true, mutate_chance);
    sentence.append(get_parent_words(parent2, false, mutate_chance));
    return new Individual(files, sentence, sentence_consts, phrase_consts);
  }
  
  StringList get_parent_words(Individual parent, boolean p1, float mutate_chance){
    IntList idxs = IntList.fromRange(0, parent.sentence.size());
    idxs.shuffle(); // randomizing the order to not only select from the first half
    StringList words = new StringList();
    int min_words = p1 ? max(parent.sentence.size() / 2, min_words_line) : parent.sentence.size() / 3; // getting the most genes from parent1 because it's always from the top half
    int max_words = p1 ? min(parent.sentence.size(), max_words_line) : parent.sentence.size() / 2;
    for(int i=0; i<int(random(min_words, max_words)); i++){
      words.append(random(0, 100) <= mutate_chance ? get_word() : parent.sentence.get(idxs.get(i)));
    }
    chosen_words.clear();
    return words;
  }
}
