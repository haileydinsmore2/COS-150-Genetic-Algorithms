class Individual{ 
  HashMap<String, HashSet<String>> files;
  StringList sentence;
  String sentence_str; // combines the strings in the words array
  Const[] sentence_consts;
  HashMap<String, Const> phrase_consts;
  int fitness;
  boolean consecutive_duplicates;
  
  Individual(HashMap<String, HashSet<String>> files, StringList sentence, Const[] sentence_consts, HashMap<String, Const> phrase_consts){
    this.files = files;
    this.sentence = sentence;
    this.sentence_consts = sentence_consts;
    this.phrase_consts = phrase_consts;
    
    this.sentence_str = join(this.sentence.toArray(), " ");
    this.consecutive_duplicates = false;
    int duplicate_count = get_duplicate_count();
    this.fitness = this.consecutive_duplicates ? 0 : (get_grammar_score() - (duplicate_count * 10));  // *10 to have extra duplicates carry more weight;
  }
  
  int get_duplicate_count(){
    HashSet<String> prev_words = new HashSet<String>();
    int duplicate_count = 0;
    for(int i=0; i<this.sentence.size(); i++){
      String word = this.sentence.get(i);
      if(prev_words.contains(word)){
        duplicate_count++;
        if(i > 0 && this.sentence.get(i - 1).equals(word)){
          this.consecutive_duplicates = true;
          break; 
        }
      }
      else{
        prev_words.add(word);
      }
    }
    return duplicate_count;
  }
  
  int get_grammar_score(){
    int word_idx = 0; 
    for(Const c : this.sentence_consts){
      int new_idx = valid_const(c, word_idx);
      if(new_idx > word_idx){ 
        word_idx = new_idx; // store the last grammatical word to know where the current constituent left off
        if(word_idx >= this.sentence.size()){ // not checking size - 1 because valid_const() returns the next index to check
          break;
        }
      }
      else if(!c.optional){ 
        break;
      }
    }
    return (word_idx * 10) - (5 * (this.sentence.size() - word_idx)); // rewarding higher %s of valid grammar
  }
  
  int valid_const(Const c, int word_idx){
    int sentence_progress = word_idx; 
    if(c.subconsts != null){
      for(Const subc : c.subconsts){
        sentence_progress = valid_const(subc, word_idx); 
        if(sentence_progress > word_idx){ 
          if(sentence_progress < this.sentence.size()){
            word_idx = sentence_progress;
            continue;
          }
          break;
         }
        else{
          if(subc.optional){
            continue;
          }
          break;
        }
      }
    }
    else{
      if(c.name.equals("x phrase")){
        sentence_progress = check_any_valid_phrase(word_idx); 
      }
      else{
        String file_name = c.name;
        if(file_name.equals("noun") && word_idx == 0){ // check pronouns first instead of proper nouns, but only if there isn't already a determiner and/or adjective before it
          file_name = "pro";
        }
        if(files.get(file_name).contains(this.sentence.get(word_idx))){  
          sentence_progress = word_idx + 1;  
        }
      }
    }
    return sentence_progress;
  }
  
  int check_any_valid_phrase(int word_idx){
    for(String k : phrase_consts.keySet()){
      int new_idx = valid_const(phrase_consts.get(k), word_idx);
      if(new_idx > word_idx){ 
        if(new_idx < this.sentence.size()){
          word_idx = check_any_valid_phrase(new_idx); // continue until the entire sentence has been checked
        }
        break;
      }
    }
    return word_idx;
  }
}
