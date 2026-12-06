--  SPDX-License-Identifier: MIT
--  Copyright (c) 2026 Sternenfisch

package body Biosphere.RNG is
   Golden : constant Word := 16#9E37_79B9_7F4A_7C15#;
   Mix_1  : constant Word := 16#BF58_476D_1CE4_E5B9#;
   Mix_2  : constant Word := 16#94D0_49BB_1331_11EB#;

   function Mix (Value : Word) return Word;
   function Split_Next (State : in out Word) return Word;

   function Mix (Value : Word) return Word is
      Z : Word := Value;
   begin
      Z := (Z xor Interfaces.Shift_Right (Z, 30)) * Mix_1;
      Z := (Z xor Interfaces.Shift_Right (Z, 27)) * Mix_2;
      return Z xor Interfaces.Shift_Right (Z, 31);
   end Mix;

   function Split_Next (State : in out Word) return Word is
   begin
      State := State + Golden;
      return Mix (State);
   end Split_Next;

   function Make (Seed : Word) return Generator is
      State : Word := Seed;
      S0    : Word;
      S1    : Word;
      S2    : Word;
      S3    : Word;
   begin
      S0 := Split_Next (State);
      S1 := Split_Next (State);
      S2 := Split_Next (State);
      S3 := Split_Next (State);
      return (Origin_Seed => Seed, S => [S0, S1, S2, S3]);
   end Make;

   function Origin (G : Generator) return Word is
   begin
      return G.Origin_Seed;
   end Origin;

   function State_Word
     (G : Generator;
      Index : Positive) return Word
   is
   begin
      return G.S (Index);
   end State_Word;

   function Next (G : in out Generator) return Word is
      Result : constant Word :=
        Interfaces.Rotate_Left (G.S (2) * 5, 7) * 9;
      T : constant Word :=
        Interfaces.Shift_Left (G.S (2), 17);
   begin
      G.S (3) := G.S (3) xor G.S (1);
      G.S (4) := G.S (4) xor G.S (2);
      G.S (2) := G.S (2) xor G.S (3);
      G.S (1) := G.S (1) xor G.S (4);
      G.S (3) := G.S (3) xor T;
      G.S (4) := Interfaces.Rotate_Left (G.S (4), 45);
      return Result;
   end Next;
end Biosphere.RNG;
