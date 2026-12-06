--  SPDX-License-Identifier: MIT
--  Copyright (c) 2026 Sternenfisch

with Biosphere.RNG;

package body Biosphere.Grid is
   use type Interfaces.Unsigned_32;
   use type Interfaces.Unsigned_64;

   Basis : constant Interfaces.Unsigned_64 :=
     16#CBF2_9CE4_8422_2325#;
   Prime : constant Interfaces.Unsigned_64 :=
     16#0000_0100_0000_01B3#;

   type Grid is array (Row_Index, Column_Index) of Cell;

   Planet     : Grid := [others => [others => <>]];
   Ready      : Boolean := False;
   Saved      : RNG.Generator;
   Saved_Seed : Interfaces.Unsigned_32 := 0;

   function Mix
     (Hash : Interfaces.Unsigned_64;
      Value : Integer) return Interfaces.Unsigned_64;

   function Mix_Wide
     (Hash : Interfaces.Unsigned_64;
      Value : Integer) return Interfaces.Unsigned_64;

   procedure Mix_Word
     (Hash : in out Interfaces.Unsigned_64;
      Value : RNG.Word);

   function Hash_Cell
     (Hash : Interfaces.Unsigned_64;
      Item : Cell) return Interfaces.Unsigned_64;

   function Hash_Planet return Interfaces.Unsigned_64;

   procedure Paint (Item : in out Cell; Tint : Integer);

   function Make_Cell
     (X : Column_Index;
      Y : Row_Index;
      G : in out RNG.Generator) return Cell;

   function Mix
     (Hash : Interfaces.Unsigned_64;
      Value : Integer) return Interfaces.Unsigned_64
   is
      Byte : constant Interfaces.Unsigned_64 :=
        Interfaces.Unsigned_64 (Value mod 256);
   begin
      return (Hash xor Byte) * Prime;
   end Mix;

   function Mix_Wide
     (Hash : Interfaces.Unsigned_64;
      Value : Integer) return Interfaces.Unsigned_64
   is
   begin
      return Mix (Mix (Hash, Value mod 256), Value / 256);
   end Mix_Wide;

   procedure Mix_Word
     (Hash : in out Interfaces.Unsigned_64;
      Value : RNG.Word)
   is
      Byte : Interfaces.Unsigned_64;
   begin
      for Shift in 0 .. 7 loop
         Byte :=
           Interfaces.Shift_Right (Value, Shift * 8) and 16#FF#;
         Hash := (Hash xor Byte) * Prime;
      end loop;
   end Mix_Word;

   function Hash_Cell
     (Hash : Interfaces.Unsigned_64;
      Item : Cell) return Interfaces.Unsigned_64
   is
      Next : Interfaces.Unsigned_64 := Hash;
   begin
      Next := Mix (Next, Item.Elevation + 128);
      Next := Mix (Next, Crust_Kind'Pos (Item.Crust));
      Next := Mix (Next, Item.Crust_Age);
      Next := Mix (Next, Item.Flow_DX + 7);
      Next := Mix (Next, Item.Flow_DY + 7);
      Next := Mix_Wide (Next, Item.Air_Temp + 800);
      Next := Mix_Wide (Next, Item.Sea_Temp + 800);
      Next := Mix (Next, Item.Humidity);
      Next := Mix (Next, Item.Cloud);
      Next := Mix (Next, Item.Rain);
      Next := Mix (Next, Item.Wind_DX + 7);
      Next := Mix (Next, Item.Wind_DY + 7);
      Next := Mix (Next, Item.Current_DX + 7);
      Next := Mix (Next, Item.Current_DY + 7);
      Next := Mix (Next, Item.Ice);
      Next := Mix (Next, Biome_Kind'Pos (Item.Biome));
      Next := Mix_Wide (Next, Item.Plant_Mass);
      for Class in Animal_Class loop
         Next := Mix (Next, Integer (Item.Animals (Class)));
      end loop;
      for Class in Life_Class loop
         Next := Mix (Next, Item.Species (Class));
      end loop;
      Next := Mix_Wide (Next, Item.City);
      Next := Mix (Next, Item.Contamination);
      Next := Mix_Wide (Next, Item.Event_Id);
      Next := Mix_Wide (Next, Item.Engine_Id);
      Next := Mix (Next, Item.Red);
      Next := Mix (Next, Item.Green);
      Next := Mix (Next, Item.Blue);
      return Next;
   end Hash_Cell;

   function Hash_Planet return Interfaces.Unsigned_64 is
      Hash : Interfaces.Unsigned_64 := Basis;
   begin
      Mix_Word (Hash, RNG.Word (Saved_Seed));
      for Index in 1 .. 4 loop
         Mix_Word (Hash, RNG.State_Word (Saved, Index));
      end loop;
      Hash := Mix_Wide (Hash, Columns);
      Hash := Mix_Wide (Hash, Rows);
      for Y in Row_Index loop
         for X in Column_Index loop
            Hash := Hash_Cell (Hash, Planet (Y, X));
         end loop;
      end loop;
      return Hash;
   end Hash_Planet;

   procedure Paint (Item : in out Cell; Tint : Integer) is
      Depth : constant Integer :=
        (Integer (Item.Elevation) + 128) / 8;
   begin
      case Item.Biome is
         when Ocean =>
            Item.Red := 16;
            Item.Green := 36 + Depth;
            Item.Blue := 110 + Depth + Tint;
         when Polar_Tundra =>
            Item.Red := 226;
            Item.Green := 232;
            Item.Blue := 236 + Tint;
         when Bare_Rock =>
            Item.Red := 148;
            Item.Green := 144 + Tint;
            Item.Blue := 136;
         when Desert =>
            Item.Red := 196;
            Item.Green := 160 + Tint;
            Item.Blue := 96;
         when Grassland =>
            Item.Red := 126;
            Item.Green := 168 + Tint;
            Item.Blue := 72;
         when Temperate_Forest =>
            Item.Red := 42;
            Item.Green := 118 + Tint;
            Item.Blue := 56;
         when Cold_Forest =>
            Item.Red := 48;
            Item.Green := 96 + Tint;
            Item.Blue := 80;
         when Jungle =>
            Item.Red := 18;
            Item.Green := 92 + Tint;
            Item.Blue := 36;
         when Swamp =>
            Item.Red := 64;
            Item.Green := 96 + Tint;
            Item.Blue := 48;
      end case;
   end Paint;

   function Make_Cell
     (X : Column_Index;
      Y : Row_Index;
      G : in out RNG.Generator) return Cell
   is
      Item     : Cell;
      Noise    : Integer;
      Latitude : Integer;
      Bowl     : Integer;
      Stripe   : Integer;
      Raw      : Integer;
   begin
      Noise := Integer (RNG.Next (G) mod 32) - 16;
      Latitude := abs (Integer (Y) - 31);
      Bowl := 40 - Latitude * 2;
      if X mod 16 < 2 then
         Stripe := -80;
      else
         Stripe := 0;
      end if;
      Raw := Bowl + Stripe + Noise;
      Item.Elevation := Raw;
      Item.Air_Temp := (32 - Latitude) * 10;
      Item.Humidity := 255 - Latitude * 6;
      Item.Cloud := Byte_Value (((X / 8) mod 3) * 40);
      Item.Rain := Item.Humidity / 3;
      if X mod 2 = 0 then
         Item.Wind_DX := 1;
      else
         Item.Wind_DX := -1;
      end if;
      if Y < 4 or else Y > 59 then
         Item.Ice := 220;
         Item.Biome := Polar_Tundra;
      elsif Raw < 0 then
         Item.Biome := Ocean;
         Item.Sea_Temp := Item.Air_Temp;
         Item.Current_DX := Item.Wind_DX;
      elsif Raw > 36 then
         Item.Biome := Bare_Rock;
      elsif X mod 32 < 4
        and then Y > 20
        and then Y < 44
      then
         Item.Biome := Swamp;
      elsif X mod 32 >= 28 then
         Item.Biome := Desert;
      elsif Y < 14 or else Y > 49 then
         Item.Biome := Cold_Forest;
      elsif Y < 22 or else Y > 41 then
         Item.Biome := Grassland;
      elsif Y < 28 or else Y > 35 then
         Item.Biome := Temperate_Forest;
      else
         Item.Biome := Jungle;
      end if;
      if Item.Biome = Ocean then
         Item.Crust := Oceanic;
      else
         Item.Crust := Continental;
      end if;
      Item.Crust_Age := Byte_Value (X);
      if Item.Biome = Ocean
        or else Item.Biome = Polar_Tundra
        or else Item.Biome = Bare_Rock
      then
         Item.Plant_Mass := 0;
      else
         Item.Plant_Mass := 400 + Item.Humidity;
      end if;
      Paint (Item, (Noise + 16) / 8);
      return Item;
   end Make_Cell;

   function Is_Ready return Boolean is
   begin
      return Ready;
   end Is_Ready;

   procedure Establish (Seed : Interfaces.Unsigned_32) is
      Stream : RNG.Generator := RNG.Make (RNG.Word (Seed));
   begin
      for Y in Row_Index loop
         for X in Column_Index loop
            Planet (Y, X) := Make_Cell (X, Y, Stream);
         end loop;
      end loop;
      Saved := Stream;
      Saved_Seed := Seed;
      Ready := True;
   end Establish;

   function Current_Seed return Interfaces.Unsigned_32 is
   begin
      return Saved_Seed;
   end Current_Seed;

   function Digest return Interfaces.Unsigned_64 is
   begin
      return Hash_Planet;
   end Digest;

   function Digest_Text return String is
      Glyphs : constant String := "0123456789abcdef";
      Result : String (1 .. 16);
      Rest   : Interfaces.Unsigned_64 := Digest;
   begin
      for I in reverse 1 .. 16 loop
         Result (I) := Glyphs (Natural (Rest mod 16) + 1);
         Rest := Rest / 16;
      end loop;
      return Result;
   end Digest_Text;

   function Probe return Interfaces.Unsigned_32 is
      Total : Interfaces.Unsigned_32 := 0;
   begin
      for Y in Row_Index loop
         for X in Column_Index loop
            Total := Total
              + Interfaces.Unsigned_32
                  (Planet (Y, X).Elevation + 128);
         end loop;
      end loop;
      return Total;
   end Probe;

   function Cell_At
     (X : Column_Index;
      Y : Row_Index) return Cell
   is
   begin
      return Planet (Y, X);
   end Cell_At;

   function Biome_At
     (X : Column_Index;
      Y : Row_Index) return Biome_Kind
   is
   begin
      return Cell_At (X, Y).Biome;
   end Biome_At;
end Biosphere.Grid;
