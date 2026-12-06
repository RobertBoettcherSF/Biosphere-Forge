with Interfaces;

--  Integer exports the page and the wasm check call. build.sh lists
--  every External_Name below for the linker.
package Biosphere.API is
   procedure Init (Seed : Integer)
     with Export, Convention => C, External_Name => "biosphere_init";

   function Probe return Integer
     with Export, Convention => C, External_Name => "biosphere_probe";

   function Digest_Low return Interfaces.Unsigned_32
     with Export, Convention => C, External_Name => "biosphere_digest_low";

   function Digest_High return Interfaces.Unsigned_32
     with Export, Convention => C, External_Name => "biosphere_digest_high";

   function Biome (X, Y : Integer) return Integer
     with Export, Convention => C, External_Name => "biosphere_biome";

   function Draw_Low (Seed, Index : Integer) return Interfaces.Unsigned_32
     with Export, Convention => C, External_Name => "biosphere_draw_low";

   function Draw_High (Seed, Index : Integer) return Interfaces.Unsigned_32
     with Export, Convention => C, External_Name => "biosphere_draw_high";

   function Colour (X, Y, Channel : Integer) return Integer
     with Export, Convention => C, External_Name => "biosphere_colour";

   function Column_Count return Integer
     with Export, Convention => C, External_Name => "biosphere_columns";

   function Row_Count return Integer
     with Export, Convention => C, External_Name => "biosphere_rows";

   function Auto_Kind (Auto_Seed, Tick : Integer) return Integer
     with Export, Convention => C, External_Name => "biosphere_auto_kind";

   function Auto_Value (Auto_Seed, Tick : Integer) return Integer
     with Export, Convention => C, External_Name => "biosphere_auto_value";
end Biosphere.API;
