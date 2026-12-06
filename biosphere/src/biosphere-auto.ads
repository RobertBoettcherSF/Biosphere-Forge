with Interfaces;

--  A deterministic list of player actions for one auto seed.
--  Each later build adds a code at the end. The page performs
--  the code through the same control the player uses.
package Biosphere.Auto is
   subtype Action_Code is Natural range 0 .. 2;

   function Kind
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive) return Action_Code;

   function Parameter
     (Auto_Seed : Interfaces.Unsigned_32;
      Tick : Positive) return Interfaces.Unsigned_32;

   function Name (Code : Action_Code) return String;
end Biosphere.Auto;
