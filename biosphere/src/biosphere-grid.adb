package body Biosphere.Grid is
   use type Interfaces.Unsigned_32;

   Ready      : Boolean := False;
   Saved_Seed : Interfaces.Unsigned_32 := 0;

   function Is_Ready return Boolean is
   begin
      return Ready;
   end Is_Ready;

   procedure Establish (Seed : Interfaces.Unsigned_32) is
   begin
      Saved_Seed := Seed;
      Ready := True;
   end Establish;

   function Digest return Interfaces.Unsigned_64 is
   begin
      if Saved_Seed = 0 then
         return 0;
      end if;
      return 0;
   end Digest;

   function Probe return Interfaces.Unsigned_32 is
   begin
      if Saved_Seed = 0 then
         return 0;
      end if;
      return 0;
   end Probe;

   function Biome_At
     (X : Column_Index;
      Y : Row_Index) return Biome_Kind
   is
   begin
      if X = 0 and then Y = 0 then
         return Bare_Rock;
      end if;
      return Bare_Rock;
   end Biome_At;
end Biosphere.Grid;
