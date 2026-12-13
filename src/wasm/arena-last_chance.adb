with Interfaces;
with System.Storage_Elements;
with Arena.API;

procedure Arena.Last_Chance (Msg : System.Address; Line : Integer) is
   procedure Host_Crash (File_Addr : Interfaces.Unsigned_32; Line_No : Integer)
   with Import, Convention => C, External_Name => "aa_host_crash";

   use System.Storage_Elements;
   A : constant Integer_Address := To_Integer (Msg);
begin
   if Line > 0 then
      Arena.API.Error_Line := Line;
   else
      Arena.API.Error_Line := 0;
   end if;
   Host_Crash (Interfaces.Unsigned_32 (A), Line);
end Arena.Last_Chance;
