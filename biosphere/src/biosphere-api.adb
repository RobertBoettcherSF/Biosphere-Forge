with Biosphere.Auto;
with Biosphere.Grid;
with Biosphere.RNG;

package body Biosphere.API is
   use type Interfaces.Unsigned_64;

   function Word_Of (Seed, Index : Integer) return RNG.Word is
      G     : RNG.Generator :=
        RNG.Make (RNG.Word (Interfaces.Unsigned_32 (Seed)));
      Value : RNG.Word := 0;
   begin
      for Drop in 1 .. Index loop
         Value := RNG.Next (G);
      end loop;
      return Value;
   end Word_Of;

   procedure Init (Seed : Integer) is
   begin
      Grid.Establish (Interfaces.Unsigned_32 (Seed));
   end Init;

   function Probe return Integer is
   begin
      return Integer (Grid.Probe);
   end Probe;

   function Digest_Low return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32 (Grid.Digest and 16#FFFF_FFFF#);
   end Digest_Low;

   function Digest_High return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32 (Interfaces.Shift_Right (Grid.Digest, 32));
   end Digest_High;

   function Biome (X, Y : Integer) return Integer is
   begin
      return Grid.Biome_Kind'Pos
        (Grid.Biome_At (Grid.Column_Index (X), Grid.Row_Index (Y)));
   end Biome;

   function Draw_Low (Seed, Index : Integer) return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32 (Word_Of (Seed, Index) and 16#FFFF_FFFF#);
   end Draw_Low;

   function Draw_High (Seed, Index : Integer) return Interfaces.Unsigned_32 is
   begin
      return Interfaces.Unsigned_32
        (Interfaces.Shift_Right (Word_Of (Seed, Index), 32));
   end Draw_High;

   function Colour (X, Y, Channel : Integer) return Integer is
      Item : constant Grid.Cell :=
        Grid.Cell_At (Grid.Column_Index (X), Grid.Row_Index (Y));
   begin
      if Channel = 0 then
         return Item.Red;
      elsif Channel = 1 then
         return Item.Green;
      else
         return Item.Blue;
      end if;
   end Colour;

   function Column_Count return Integer is
   begin
      return Grid.Columns;
   end Column_Count;

   function Row_Count return Integer is
   begin
      return Grid.Rows;
   end Row_Count;

   function Auto_Kind (Auto_Seed, Tick : Integer) return Integer is
   begin
      return Auto.Kind
        (Interfaces.Unsigned_32 (Auto_Seed), Positive (Tick));
   end Auto_Kind;

   function Auto_Value (Auto_Seed, Tick : Integer) return Integer is
   begin
      return Integer
        (Auto.Parameter (Interfaces.Unsigned_32 (Auto_Seed), Positive (Tick)));
   end Auto_Value;
end Biosphere.API;
