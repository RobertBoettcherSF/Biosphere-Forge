--  SPDX-License-Identifier: MIT
--  Copyright (c) 2026 Sternenfisch

with Interfaces;

--  One planet surface: 128 columns by 64 rows of cell records.
--  Establish fills a latitude test pattern from a seeded stream.
--  Digest hashes that state. Rendering reads it and does not
--  change it.
package Biosphere.Grid is
   Columns : constant Natural := 128;
   Rows    : constant Natural := 64;

   subtype Column_Index is Natural range 0 .. Columns - 1;
   subtype Row_Index is Natural range 0 .. Rows - 1;

   type Crust_Kind is (Oceanic, Continental);

   type Biome_Kind is
     (Bare_Rock,
      Polar_Tundra,
      Cold_Forest,
      Desert,
      Grassland,
      Temperate_Forest,
      Jungle,
      Swamp,
      Ocean);

   subtype Elevation_Value is Integer range -128 .. 127;
   subtype Tiny_Delta is Integer range -7 .. 7;
   subtype Temp_Value is Integer range -800 .. 1_500;
   subtype Byte_Value is Natural range 0 .. 255;
   subtype Mass_Value is Natural range 0 .. 65_535;
   subtype Index_Value is Natural range 0 .. 65_535;
   subtype Species_Value is Natural range 1 .. 16;

   type Life_Class is range 1 .. 15;
   type Animal_Class is range 1 .. 14;
   type Animal_Row is array (Animal_Class) of Byte_Value;
   type Species_Row is array (Life_Class) of Species_Value;

   type Cell is record
      Elevation     : Elevation_Value := 0;
      Crust         : Crust_Kind := Oceanic;
      Crust_Age     : Byte_Value := 0;
      Flow_DX       : Tiny_Delta := 0;
      Flow_DY       : Tiny_Delta := 0;
      Air_Temp      : Temp_Value := 0;
      Sea_Temp      : Temp_Value := 0;
      Humidity      : Byte_Value := 0;
      Cloud         : Byte_Value := 0;
      Rain          : Byte_Value := 0;
      Wind_DX       : Tiny_Delta := 0;
      Wind_DY       : Tiny_Delta := 0;
      Current_DX    : Tiny_Delta := 0;
      Current_DY    : Tiny_Delta := 0;
      Ice           : Byte_Value := 0;
      Biome         : Biome_Kind := Bare_Rock;
      Plant_Mass    : Mass_Value := 0;
      Animals       : Animal_Row := [others => 0];
      Species       : Species_Row := [others => 1];
      City          : Index_Value := 0;
      Contamination : Byte_Value := 0;
      Event_Id      : Index_Value := 0;
      Engine_Id     : Index_Value := 0;
      Red           : Byte_Value := 0;
      Green         : Byte_Value := 0;
      Blue          : Byte_Value := 0;
   end record;

   function Is_Ready return Boolean;

   procedure Establish (Seed : Interfaces.Unsigned_32)
     with Post => Is_Ready;

   function Current_Seed return Interfaces.Unsigned_32
     with Pre => Is_Ready;

   function Digest return Interfaces.Unsigned_64
     with Pre => Is_Ready;

   function Digest_Text return String
     with Pre => Is_Ready,
          Post => Digest_Text'Result'Length = 16;

   function Probe return Interfaces.Unsigned_32
     with Pre => Is_Ready;

   function Cell_At
     (X : Column_Index;
      Y : Row_Index) return Cell
     with Pre => Is_Ready;

   function Biome_At
     (X : Column_Index;
      Y : Row_Index) return Biome_Kind
     with Pre => Is_Ready;
end Biosphere.Grid;
