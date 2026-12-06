with Biosphere.RNG;

package body Biosphere.Auto is
   use type Interfaces.Unsigned_32;
   use type RNG.Word;

   procedure Draw
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive;
      Kind_Word : out RNG.Word;
      Value_Word : out RNG.Word);

   procedure Draw
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive;
      Kind_Word : out RNG.Word;
      Value_Word : out RNG.Word)
   is
      G : RNG.Generator := RNG.Make (RNG.Word (Auto_Seed));
   begin
      Kind_Word := 0;
      Value_Word := 0;
      for Step in 1 .. Tick loop
         Kind_Word := RNG.Next (G);
         Value_Word := RNG.Next (G);
         exit when Step = Tick;
      end loop;
   end Draw;

   function Code
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive) return Action_Code
   is
      Kind_Word  : RNG.Word;
      Value_Word : RNG.Word;
   begin
      Draw (Auto_Seed, Tick, Kind_Word, Value_Word);
      return Action_Code (Natural (Kind_Word mod 3));
   end Code;

   function Kind
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive) return Action_Code
   is
   begin
      return Code (Auto_Seed, Tick);
   end Kind;

   function Parameter
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive) return Interfaces.Unsigned_32
   is
      Kind_Word  : RNG.Word;
      Value_Word : RNG.Word;
   begin
      Draw (Auto_Seed, Tick, Kind_Word, Value_Word);
      case Code (Auto_Seed, Tick) is
         when 0 =>
            return Interfaces.Unsigned_32
              (Value_Word and 16#7FFF_FFFF#);
         when 1 =>
            return 128
              + Interfaces.Unsigned_32 (Value_Word and 16#3FF#);
         when 2 =>
            return 0;
      end case;
   end Parameter;

   function Name (Code : Action_Code) return String is
   begin
      case Code is
         when 0 =>
            return "seed";
         when 1 =>
            return "resize";
         when 2 =>
            return "report";
      end case;
   end Name;
end Biosphere.Auto;
