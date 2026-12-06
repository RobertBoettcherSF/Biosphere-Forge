with Biosphere.Build_Stamp;

package body Biosphere is
   function Name return String is
   begin
      return "Biosphere Forge";
   end Name;

   function Version return String is
   begin
      return Build_Stamp.Version;
   end Version;

   function Sha return String is
   begin
      return Build_Stamp.Sha;
   end Sha;

   function Stamp return String is
   begin
      return Build_Stamp.Stamp;
   end Stamp;
end Biosphere;
