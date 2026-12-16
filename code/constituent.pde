class Const{
  String name;
  boolean optional;
  Const[] subconsts; // for phrases that have multiple pieces unlike single words
  
  Const(String name, boolean optional, Const[] subconsts){
    this.name = name;
    this.optional = optional;
    this.subconsts = subconsts;
  }
}
