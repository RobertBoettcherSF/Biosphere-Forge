with Ada.Command_Line;
with Ada.Text_IO;
with Biosphere.Auto;
with Biosphere.Grid;
with Biosphere.RNG;
with Interfaces;

procedure Biosphere_Check is
   use type Biosphere.RNG.Word;

   function Hex (Value : Biosphere.RNG.Word) return String is
      Glyphs : constant String := "0123456789abcdef";
      Result : String (1 .. 16);
      Rest   : Biosphere.RNG.Word := Value;
   begin
      for I in reverse 1 .. 16 loop
         Result (I) := Glyphs (Natural (Rest mod 16) + 1);
         Rest := Rest / 16;
      end loop;
      return Result;
   end Hex;

   procedure Report_Draw
     (Seed : Biosphere.RNG.Word;
      Count : Positive)
   is
      G : Biosphere.RNG.Generator := Biosphere.RNG.Make (Seed);
   begin
      for I in 1 .. Count loop
         Ada.Text_IO.Put_Line
           ("R" & Seed'Image & I'Image & " " & Hex (Biosphere.RNG.Next (G)));
      end loop;
   end Report_Draw;
begin
   if Ada.Command_Line.Argument_Count = 1
     and then Ada.Command_Line.Argument (1) = "--version"
   then
      Ada.Text_IO.Put_Line (Biosphere.Stamp);
      return;
   end if;

   if Ada.Command_Line.Argument_Count = 1
     and then Ada.Command_Line.Argument (1) = "--auto"
   then
      Biosphere.Grid.Establish (42);
      for Tick in 1 .. 8 loop
         declare
            Code : constant Biosphere.Auto.Action_Code :=
              Biosphere.Auto.Kind (7, Tick);
            Amount : constant Interfaces.Unsigned_32 :=
              Biosphere.Auto.Parameter (7, Tick);
         begin
            if Code = 0 then
               Biosphere.Grid.Establish (Amount);
            end if;
            Ada.Text_IO.Put_Line
              ("A 7" & Tick'Image & " "
               & Biosphere.Auto.Name (Code)
               & Amount'Image & " "
               & Hex (Biosphere.Grid.Digest));
         end;
      end loop;
      Ada.Text_IO.Put_Line ("Z 7 " & Hex (Biosphere.Grid.Digest));
      return;
   end if;

   Report_Draw (42, 4);
   Report_Draw (1, 1);
   Biosphere.Grid.Establish (42);
   Ada.Text_IO.Put_Line ("D 42 " & Hex (Biosphere.Grid.Digest));
   Ada.Text_IO.Put_Line ("P 42" & Biosphere.Grid.Probe'Image);
   Ada.Text_IO.Put_Line
     ("C 0 0" & Biosphere.Grid.Biome_Kind'Pos
        (Biosphere.Grid.Biome_At (0, 0))'Image);
   Ada.Text_IO.Put_Line
     ("C 0 32" & Biosphere.Grid.Biome_Kind'Pos
        (Biosphere.Grid.Biome_At (0, 32))'Image);
   declare
      First : constant Interfaces.Unsigned_64 := Biosphere.Grid.Digest;
   begin
      Biosphere.Grid.Establish (99);
      if Biosphere.Grid.Digest = First then
         Ada.Text_IO.Put_Line ("N same");
      else
         Ada.Text_IO.Put_Line ("N differ");
      end if;
   end;

   if Ada.Command_Line.Argument_Count = 1
     and then Ada.Command_Line.Argument (1) = "--engine-check"
   then
      Biosphere.Grid.Establish (42);
      Ada.Text_IO.Put_Line
        ("engine-check seed 42 " & Hex (Biosphere.Grid.Digest));
      Ada.Text_IO.Put_Line
        ("engine-check probe" & Biosphere.Grid.Probe'Image);
   end if;
end Biosphere_Check;
