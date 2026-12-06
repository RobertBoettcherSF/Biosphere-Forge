with Interfaces;
use type Interfaces.Unsigned_64;

package body Biosphere.RNG is
   function Make (Seed : Word) return Generator is
   begin
      return (Seed => Seed);
   end Make;

   function Next (G : in out Generator) return Word is
   begin
      if G.Seed = 0 then
         return 0;
      end if;
      return 0;
   end Next;
end Biosphere.RNG;
