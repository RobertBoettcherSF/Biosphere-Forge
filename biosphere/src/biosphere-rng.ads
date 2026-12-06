--  SPDX-License-Identifier: MIT
--  Copyright (c) 2026 Sternenfisch

with Interfaces;
use type Interfaces.Unsigned_64;

--  Deterministic PRNG. xoshiro256** with a SplitMix64 seed.
--  Integer arithmetic only, so native and WASM agree.
package Biosphere.RNG is
   subtype Word is Interfaces.Unsigned_64;

   --  Open a stream with Make. A default object is not a stream
   --  to draw from; its state exists only to satisfy the invariant.
   type Generator is private;

   function Make (Seed : Word) return Generator
     with Post => Origin (Make'Result) = Seed;

   function Origin (G : Generator) return Word;

   function State_Word
     (G : Generator;
      Index : Positive) return Word
     with Pre => Index <= 4;

   function Next (G : in out Generator) return Word;

private
   type State_Words is array (1 .. 4) of Word;

   function Alive (S : State_Words) return Boolean is
     (S (1) /= 0 or else S (2) /= 0
      or else S (3) /= 0 or else S (4) /= 0);

   --  (1, 0, 0, 0) only satisfies Alive for default initialization.
   type Generator is record
      Origin_Seed : Word := 0;
      S           : State_Words := [1, 0, 0, 0];
   end record
     with Type_Invariant => Alive (Generator.S);
end Biosphere.RNG;
