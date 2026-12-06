with Interfaces;

package Biosphere.RNG is
   subtype Word is Interfaces.Unsigned_64;

   type Generator is private;

   function Make (Seed : Word) return Generator;
   function Next (G : in out Generator) return Word;

private
   type Generator is record
      Seed : Word := 0;
   end record;
end Biosphere.RNG;
