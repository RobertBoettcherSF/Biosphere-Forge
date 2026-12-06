with Interfaces;
with System.Storage_Elements;

procedure Biosphere.Last_Chance (Msg : System.Address; Line : Integer) is
   procedure Host_Crash (Msg_Addr : Interfaces.Unsigned_32; Line_No : Integer)
     with Import, Convention => C, External_Name => "biosphere_host_crash",
          No_Return;

   use System.Storage_Elements;
begin
   Host_Crash (Interfaces.Unsigned_32 (To_Integer (Msg)), Line);
end Biosphere.Last_Chance;
