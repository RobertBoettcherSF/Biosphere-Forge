with Interfaces;

package Biosphere.Grid is
   Columns : constant Natural := 128;
   Rows    : constant Natural := 64;

   subtype Column_Index is Natural range 0 .. Columns - 1;
   subtype Row_Index is Natural range 0 .. Rows - 1;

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

   function Is_Ready return Boolean;

   procedure Establish (Seed : Interfaces.Unsigned_32)
     with Post => Is_Ready;

   function Digest return Interfaces.Unsigned_64
     with Pre => Is_Ready;

   function Probe return Interfaces.Unsigned_32
     with Pre => Is_Ready;

   function Biome_At
     (X : Column_Index;
      Y : Row_Index) return Biome_Kind
     with Pre => Is_Ready;
end Biosphere.Grid;
